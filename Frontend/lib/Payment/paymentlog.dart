import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/supplylog.dart';
import '../../Helper/showTopSnackBar.dart';
import '../Notification/notification.dart';
import '../Widget/Bar/appbar.dart';
import '../Widget/Drawer/custom_drawer.dart';

class PaymentLog extends StatefulWidget {
  final List<Map<String, dynamic>> supplyLogs;

  const PaymentLog({super.key, required this.supplyLogs});

  @override
  State<PaymentLog> createState() => _PaymentLogState();
}

class _PaymentLogState extends State<PaymentLog> {
  final SupplylogApi _api = SupplylogApi();
  List<Map<String, dynamic>> _logs = [];
  List<Map<String, dynamic>> _approvedLogs = [];
  List<Map<String, dynamic>> _pendingLogs = [];
  List<Map<String, dynamic>> _paidLogs = [];
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Map<String, TextEditingController> _paidControllers = {};
  Map<String, bool> _hasUnsavedChanges = {};
  Map<String, double> _originalPaidAmounts = {};
  final NotificationService _notificationService = NotificationService();

  final String imageBaseUrl = 'https://msebackend02.sparklab.pk/uploads/';

  // Filter fields
  String? _selectedLocation;
  String? _selectedVendor;
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  String? _selectedStatus = 'All';

  // Unique lists for filters
  List<String> _locations = [];
  List<String> _vendors = [];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    DateTime now = DateTime.now();
    _selectedStartDate = DateTime(now.year, now.month, 1);
    _selectedEndDate = now;
    _selectedStatus = 'All';
    _selectedVendor = null;
    _selectedLocation = null;
    _fetchLogs();
    _initializeOriginalAmounts();
  }

  void _initializeOriginalAmounts() {
    _originalPaidAmounts.clear();
    _hasUnsavedChanges.clear();
    for (var log in _logs) {
      final logId = log['id'].toString();
      final paidAmount =
          double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0.0;
      _originalPaidAmounts[logId] = paidAmount;
      _hasUnsavedChanges[logId] = false;
    }
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _notificationService.createNotificationChannel(
      channelId: 'payment_updates',
      channelName: 'Payment Updates',
      channelDescription: 'Notifications for payment updates',
    );
    await _notificationService.requestNotificationPermission();
  }

  Future<void> _fetchLogs() async {
    try {
      final logs = await _api.fetchSupplyLog();
      setState(() {
        _logs = logs;

        _locations = _logs
            .map<String?>((e) => e['location_description'] as String?)
            .where((desc) => desc != null && desc.isNotEmpty)
            .cast<String>()
            .toSet()
            .toList();

        _vendors = _logs
            .map<String?>((e) => e['vendor_description'] as String?)
            .where((desc) => desc != null && desc.isNotEmpty)
            .cast<String>()
            .toSet()
            .toList();

        _applyFilters();
      });
      _initializeOriginalAmounts();
    } catch (e) {
      print('Error fetching logs: $e');
    }
  }

  final baseUrl = "https://msebackend02.sparklab.pk/api/supplylog";

  Future<void> updatePaidAmount(String id, double paidAmount) async {
    final uri = Uri.parse('$baseUrl/edit/$id');

    try {
      final response = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'paid_amount': paidAmount}),
      );

      print('Paid amount update response: ${response.statusCode}');
      print('Paid amount update body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to update paid amount');
      }
    } catch (e) {
      print('Error updating paid amount: $e');
      throw Exception('Error updating paid amount');
    }
  }

  bool _isApproved(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  void _applyFilters() {
    final filtered = _logs.where((log) {
      // Date filter
      if (_selectedStartDate != null || _selectedEndDate != null) {
        try {
          DateTime logDate = DateTime.parse(log['date']);
          if (_selectedStartDate != null &&
              logDate.isBefore(_selectedStartDate!)) {
            return false;
          }
          if (_selectedEndDate != null &&
              logDate.isAfter(_selectedEndDate!.add(Duration(days: 1)))) {
            return false;
          }
        } catch (e) {
          print('Error parsing log date: $e');
        }
      }

      bool matchesLocation = _selectedLocation == null ||
          _selectedLocation == 'All' ||
          (log['location_description'] ?? 'Unknown Location') ==
              _selectedLocation;

      bool matchesVendor = _selectedVendor == null ||
          _selectedVendor == 'All' ||
          (log['vendor_description'] ?? 'Unknown Vendor') == _selectedVendor;

      return matchesLocation && matchesVendor;
    }).toList();

    setState(() {
      _approvedLogs =
          filtered.where((log) => _isApproved(log['isApproved'])).toList();

      // Apply status filter here
      if (_selectedStatus == 'All') {
        _pendingLogs = _approvedLogs
            .where((log) => _calculatePendingAmount(log) > 0)
            .toList();
        _paidLogs = _approvedLogs
            .where((log) => _calculatePendingAmount(log) <= 0)
            .toList();
      } else if (_selectedStatus == 'Pending') {
        _pendingLogs = _approvedLogs
            .where((log) => _calculatePendingAmount(log) > 0)
            .toList();
        _paidLogs = [];
      } else if (_selectedStatus == 'Paid') {
        _pendingLogs = [];
        _paidLogs = _approvedLogs
            .where((log) => _calculatePendingAmount(log) <= 0)
            .toList();
      }
    });
  }

  String formatDate(String isoDate) {
    try {
      final DateTime parsedDate = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (_) {
      return isoDate;
    }
  }

  String formatAmount(double amount) {
    final formatter = NumberFormat('###,###,###', 'en_IN');
    return formatter.format(amount.round());
  }

  double _calculateTotalAmount(List<Map<String, dynamic>> logs) {
    return logs.fold(0.0, (sum, log) {
      final weight =
          double.tryParse(log['vehicleweight']?.toString() ?? '0') ?? 0.0;
      final rate = double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;
      return sum + (weight * rate);
    });
  }

  double _calculatePendingAmount(Map<String, dynamic> log) {
    final weight =
        double.tryParse(log['vehicleweight']?.toString() ?? '0') ?? 0.0;
    final rate = double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;
    final paid = double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0.0;

    final total = weight * rate;
    final pending = total - paid;

    return pending < 0 ? 0 : pending;
  }

  // Calculate grand total pending amount
  double _calculateGrandPendingAmount() {
    return _pendingLogs.fold(0.0, (sum, log) {
      return sum + _calculatePendingAmount(log);
    });
  }

  // Calculate grand total paid amount
  double _calculateGrandPaidAmount() {
    return _paidLogs.fold(0.0, (sum, log) {
      final paidAmount =
          double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0.0;
      return sum + paidAmount;
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _selectedStartDate = picked;
        } else {
          _selectedEndDate = picked;
        }
      });
      _applyFilters();
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedVendor = null; // Change from 'All' to null
      _selectedLocation = null; // Change from 'All' to null
      _selectedStatus = 'All';
      DateTime now = DateTime.now();
      _selectedStartDate =
          DateTime(now.year, now.month, 1); // Reset to month start
      _selectedEndDate = now;
    });
    _applyFilters();
  }

  Future<void> _savePaidAmount(String logId, Map<String, dynamic> log) async {
    final newPaidAmount =
        double.tryParse(_paidControllers[logId]?.text ?? '0') ?? 0.0;
    final totalAmount = _calculateTotalAmount([log]);

    // Validate that paid amount doesn't exceed total
    if (newPaidAmount > totalAmount) {
      showTopMessage(context, 'Paid amount cannot exceed total amount',
          isError: true);
      _paidControllers[logId]?.text =
          _originalPaidAmounts[logId]?.toString() ?? '0';
      return;
    }

    // Declare logIndex before try block
    final logIndex = _logs.indexWhere((l) => l['id'].toString() == logId);

    try {
      // Update the log data with the new paid amount
      if (logIndex != -1) {
        setState(() {
          _logs[logIndex]['paid_amount'] = newPaidAmount;
        });
      }

      // API call code (same as before)
      final vehiclePhotoName = log['vehiclephoto']?.toString() ?? '';
      final invoicepdfName = log['invoicepdf']?.toString() ?? '';

      File? vehiclePhoto;
      File? invoicepdf;

      if (vehiclePhotoName.isNotEmpty) {
        final vehiclePhotoPath =
            '/storage/emulated/0/Download/$vehiclePhotoName';
        if (await File(vehiclePhotoPath).exists()) {
          vehiclePhoto = File(vehiclePhotoPath);
        }
      }

      if (invoicepdfName.isNotEmpty) {
        final invoicepdfPath = '/storage/emulated/0/Download/$invoicepdfName';
        if (await File(invoicepdfPath).exists()) {
          invoicepdf = File(invoicepdfPath);
        }
      }

      await _api.editSupplyLog(
        logId,
        log['date']?.toString() ?? '',
        log['invoicenumber']?.toString() ?? '',
        log['vehicleweight']?.toString() ?? '',
        log['vendor_id']?.toString() ?? '',
        log['location_id']?.toString() ?? '',
        log['fueltype_id']?.toString() ?? '',
        log['fuel_rate']?.toString() ?? '',
        log['value']?.toString() ?? '',
        log['gst']?.toString() ?? '',
        log['gstAmount']?.toString() ?? '',
        log['totalValue']?.toString() ?? '',
        newPaidAmount.toString(),
        vehiclePhoto ?? File(''),
        invoicepdf ?? File(''),
      );

      showTopMessage(context, 'Paid amount updated successfully');

      final remainingAmount = _calculatePendingAmount(log);
      final isFullyPaid = remainingAmount <= 0;

      await _notificationService.showPaymentNotification(
        vendorName: log['vendor_description'] ?? 'Unknown Vendor',
        paidAmount: newPaidAmount,
        remainingAmount: remainingAmount,
        invoicenumber: log['invoicenumber'] ?? 'Unknown',
        isFullyPaid: isFullyPaid,
        formatAmount: formatAmount,
      );

      // Update original amount and clear unsaved changes
      setState(() {
        _originalPaidAmounts[logId] = newPaidAmount;
        _hasUnsavedChanges[logId] = false;
      });

      _applyFilters();
    } catch (e) {
      // Revert the change if API call fails
      setState(() {
        if (logIndex != -1) {
          _logs[logIndex]['paid_amount'] = _originalPaidAmounts[logId] ?? 0.0;
        }
        _paidControllers[logId]?.text =
            _originalPaidAmounts[logId]?.toString() ?? '0';
      });
      showTopMessage(context, 'Failed to update paid amount: $e',
          isError: true);
    }
  }

  Future<void> _togglePaymentStatus(
      String logId, Map<String, dynamic> log, bool markAsPaid) async {
    final totalAmount = _calculateTotalAmount([log]);
    final currentPaidAmount =
        double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0.0;

    double newPaidAmount;

    if (markAsPaid) {
      // Mark as fully paid
      newPaidAmount = totalAmount;
    } else {
      // Mark as unpaid (revert to 0)
      newPaidAmount = 0.0;
    }

    final logIndex = _logs.indexWhere((l) => l['id'].toString() == logId);
    try {
      // Update the log data
      if (logIndex != -1) {
        setState(() {
          _logs[logIndex]['paid_amount'] = newPaidAmount;
        });
      }

      // API call
      final vehiclePhotoName = log['vehiclephoto']?.toString() ?? '';
      final invoicepdfName = log['invoicepdf']?.toString() ?? '';

      File? vehiclePhoto;
      File? invoicepdf;

      if (vehiclePhotoName.isNotEmpty) {
        final vehiclePhotoPath =
            '/storage/emulated/0/Download/$vehiclePhotoName';
        if (await File(vehiclePhotoPath).exists()) {
          vehiclePhoto = File(vehiclePhotoPath);
        }
      }

      if (invoicepdfName.isNotEmpty) {
        final invoicepdfPath = '/storage/emulated/0/Download/$invoicepdfName';
        if (await File(invoicepdfPath).exists()) {
          invoicepdf = File(invoicepdfPath);
        }
      }

      await _api.editSupplyLog(
        logId,
        log['date']?.toString() ?? '',
        log['invoicenumber']?.toString() ?? '',
        log['vehicleweight']?.toString() ?? '',
        log['vendor_id']?.toString() ?? '',
        log['location_id']?.toString() ?? '',
        log['fueltype_id']?.toString() ?? '',
        log['fuel_rate']?.toString() ?? '',
        log['value']?.toString() ?? '',
        log['gst']?.toString() ?? '',
        log['gstAmount']?.toString() ?? '',
        log['totalValue']?.toString() ?? '',
        newPaidAmount.toString(),
        vehiclePhoto ?? File(''),
        invoicepdf ?? File(''),
      );

      showTopMessage(
          context, markAsPaid ? 'Marked as fully paid' : 'Marked as unpaid');

      final remainingAmount = _calculatePendingAmount(log);
      final isFullyPaid = remainingAmount <= 0;

      await _notificationService.showPaymentNotification(
        vendorName: log['vendor_description'] ?? 'Unknown Vendor',
        paidAmount: newPaidAmount,
        remainingAmount: remainingAmount,
        invoicenumber: log['invoicenumber'] ?? 'Unknown',
        isFullyPaid: isFullyPaid,
        formatAmount: formatAmount,
      );

      // Update original amount and clear unsaved changes
      setState(() {
        _originalPaidAmounts[logId] = newPaidAmount;
        _hasUnsavedChanges[logId] = false;
        _paidControllers[logId]?.text = newPaidAmount.toString();
      });

      _applyFilters();
    } catch (e) {
      // Revert on error
      setState(() {
        if (logIndex != -1) {
          _logs[logIndex]['paid_amount'] = currentPaidAmount;
        }
      });
      showTopMessage(context, 'Failed to update payment status: $e',
          isError: true);
    }
  }

  Widget _buildFilterSection() {
    return Container(
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filters',
                  style:
                      TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: _resetFilters,
                child: Text('Reset All',
                    style: TextStyle(color: Colors.blue, fontSize: 14.sp)),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // FIXED VENDOR FILTER
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vendor:',
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
              SizedBox(height: 1.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: DropdownButton<String>(
                  value: _selectedVendor,
                  hint:
                      Text('Select Vendor', style: TextStyle(fontSize: 14.sp)),
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedVendor = value == 'All' ? null : value;
                    });
                    _applyFilters();
                  },
                  items: ['All', ..._vendors]
                      .map((vendor) => DropdownMenuItem(
                            value: vendor,
                            child:
                                Text(vendor, style: TextStyle(fontSize: 14.sp)),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // FIXED LOCATION FILTER
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Location:',
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
              SizedBox(height: 1.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: DropdownButton<String>(
                  value: _selectedLocation,
                  hint: Text('Select Location',
                      style: TextStyle(fontSize: 14.sp)),
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedLocation = value == 'All' ? null : value;
                    });
                    _applyFilters();
                  },
                  items: ['All', ..._locations]
                      .map((location) => DropdownMenuItem(
                            value: location,
                            child: Text(location,
                                style: TextStyle(fontSize: 14.sp)),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // FIXED STATUS FILTER
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status:',
                  style:
                      TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
              SizedBox(height: 1.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: DropdownButton<String>(
                  value: _selectedStatus,
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                    _applyFilters();
                  },
                  items: ['All', 'Pending', 'Paid']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child:
                                Text(status, style: TextStyle(fontSize: 14.sp)),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // DATE RANGE FILTER (existing implementation is mostly correct)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('From Date:',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w500)),
                    SizedBox(height: 1.h),
                    GestureDetector(
                      onTap: () => _selectDate(context, true),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(2.w),
                        ),
                        child: Text(
                          _selectedStartDate != null
                              ? DateFormat('yyyy-MM-dd')
                                  .format(_selectedStartDate!)
                              : 'Select Date',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('To Date:',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w500)),
                    SizedBox(height: 1.h),
                    GestureDetector(
                      onTap: () => _selectDate(context, false),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(2.w),
                        ),
                        child: Text(
                          _selectedEndDate != null
                              ? DateFormat('yyyy-MM-dd')
                                  .format(_selectedEndDate!)
                              : 'Select Date',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget(String? imagePath, String label) {
    if (imagePath == null || imagePath.isEmpty) {
      return Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12)),
          SizedBox(height: 4),
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.image_not_supported, color: Colors.grey[600]),
          ),
        ],
      );
    }

    final imageUrl = imageBaseUrl + imagePath;
    print('Loading image: $imageUrl'); // Debug log

    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12)),
        SizedBox(height: 4),
        Container(
          height: 80,
          width: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              imageUrl,
              height: 80,
              width: 80,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                print('Error loading image $imageUrl: $error');
                return Container(
                  color: Colors.red[100],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red),
                      Text('Failed to load',
                          style: TextStyle(fontSize: 8, color: Colors.red)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log, {required bool isPending}) {
    final logId = log['id'].toString();
    final pendingAmount = _calculatePendingAmount(log);
    final totalAmount = _calculateTotalAmount([log]);
    final paidAmount =
        double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0.0;

    // Initialize controller if it doesn't exist
    if (!_paidControllers.containsKey(logId)) {
      _paidControllers[logId] =
          TextEditingController(text: paidAmount.toString());
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with vendor name and toggle switch
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    log['vendor_description'] ??
                        'Vendor #${log['vendor_id'] ?? 'Unknown'}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Switch(
                      value: !isPending,
                      onChanged: (bool value) {
                        _togglePaymentStatus(logId, log, value);
                      },
                      activeColor: Colors.green,
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 12),

            // Details section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(log['location_description'] ??
                        'Location #${log['location_id'] ?? 'Unknown'}'),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(formatDate(log['date'] ?? '')),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_shipping,
                        size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(log['invoicenumber'] ?? 'Unknown Vehicle'),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.scale, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                        '${formatAmount(double.tryParse(log['vehicleweight']?.toString() ?? '0') ?? 0)} kg'),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.grass, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text("Fuel Type ${log['fueltype_description'] ?? ''}"),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.monetization_on,
                        size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                        'Rate: Rs ${formatAmount(double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0)}'),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.money, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text('Total: Rs ${formatAmount(totalAmount)}'),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.paid, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                        'Total Paid: Rs ${formatAmount(double.tryParse(log['paid_amount']?.toString() ?? '0') ?? 0)}'),
                  ],
                ),
                SizedBox(height: 4),

                // Payment input section (only for pending payments)
                if (isPending)
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet,
                          size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Paid: Rs '),
                                Expanded(
                                  child: TextFormField(
                                    controller: _paidControllers[logId],
                                    keyboardType:
                                        TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: InputDecoration(
                                      hintText: 'Enter paid amount',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: 8, horizontal: 8),
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (value) {
                                      final newAmount =
                                          double.tryParse(value) ?? 0.0;
                                      final originalAmount =
                                          _originalPaidAmounts[logId] ?? 0.0;

                                      setState(() {
                                        _hasUnsavedChanges[logId] =
                                            newAmount != originalAmount;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            if (_hasUnsavedChanges[logId] == true)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () =>
                                          _savePaidAmount(logId, log),
                                      icon: Icon(Icons.save, size: 16),
                                      label: Text('Save',
                                          style: TextStyle(fontSize: 12)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        minimumSize: Size(0, 0),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    TextButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          _paidControllers[logId]?.text =
                                              _originalPaidAmounts[logId]
                                                      ?.toString() ??
                                                  '0';
                                          _hasUnsavedChanges[logId] = false;
                                        });
                                      },
                                      icon: Icon(Icons.cancel, size: 16),
                                      label: Text('Cancel',
                                          style: TextStyle(fontSize: 12)),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        minimumSize: Size(0, 0),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                SizedBox(height: 4),

                // Pending amount display
                Row(
                  children: [
                    Icon(Icons.pending,
                        size: 16,
                        color: isPending ? Colors.deepOrange : Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      isPending
                          ? 'Pending: Rs ${formatAmount(pendingAmount)}'
                          : 'Fully Paid',
                      style: TextStyle(
                        color: isPending ? Colors.deepOrange : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 8),

                if ((log['vehiclephoto']?.toString().isNotEmpty ?? false) ||
                    (log['weightslip']?.toString().isNotEmpty ?? false))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        if (log['vehiclephoto'] != null &&
                            log['vehiclephoto'].toString().isNotEmpty)
                          Expanded(
                            child: _buildImageWidget(
                                log['vehiclephoto'].toString(),
                                "Vehicle Photo"),
                          ),
                        if (log['weightslip'] != null &&
                            log['weightslip'].toString().isNotEmpty)
                          Expanded(
                            child: _buildImageWidget(
                                log['weightslip'].toString(), "Weight Slip"),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _paidControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: "Payment Log",
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterSection(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Pending Payments (${_pendingLogs.length})',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Total: ${formatAmount(_calculateGrandPendingAmount())}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  _pendingLogs.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Text(
                              'No pending payments.',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _pendingLogs.length,
                          itemBuilder: (context, index) {
                            return _buildLogCard(_pendingLogs[index],
                                isPending: true);
                          },
                        ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Text(
                        'Paid Payments (${_paidLogs.length})',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Spacer(),
                      Text(
                        'Total: ${formatAmount(_calculateGrandPaidAmount())}',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  _paidLogs.isEmpty
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Text(
                              'No paid transactions.',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: _paidLogs.length,
                          itemBuilder: (context, index) {
                            return _buildLogCard(_paidLogs[index],
                                isPending: false);
                          },
                        ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
