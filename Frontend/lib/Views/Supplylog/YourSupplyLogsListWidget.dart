import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/assignment.dart';
import '../../Api/supplylog.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Notification/notification.dart';
import '../../Views/Supplylog/supply_log.dart';

class YourSupplyLogsListWidget extends StatefulWidget {
  final List<Map<String, dynamic>> supplyLogs;

  const YourSupplyLogsListWidget({super.key, required this.supplyLogs});

  @override
  State<YourSupplyLogsListWidget> createState() =>
      _YourSupplyLogsListWidgetState();
}

class _YourSupplyLogsListWidgetState extends State<YourSupplyLogsListWidget> {
  final SupplylogApi _api = SupplylogApi();
  List<Map<String, dynamic>> _logs = [];
  List<Map<String, dynamic>> _approvedLogs = [];
  List<Map<String, dynamic>> _unapprovedLogs = [];
  Map<String, TextEditingController> _fuelRateControllers = {};
  final NotificationService _notificationService = NotificationService();
  final AssignmentApi _rateApi = AssignmentApi();
  Map<String, dynamic> _latestRates = {};

  String? roleId;

  final String imageBaseUrl = 'https://msebackend02.sparklab.pk/uploads/';

  // Filter fields
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _selectedLocation;
  String? _selectedVendor;

  // Unique lists for filters
  List<String> _locations = [];
  List<String> _vendors = [];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _loadRoleId();
    _fetchLogs();
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
    await _notificationService.createNotificationChannel(
      channelId: 'Supply Log Approval',
      channelName: 'Supply Log Approval',
      channelDescription: 'Notifications for Supply Log Approval',
    );
    await _notificationService.requestNotificationPermission();
  }

  // Add these methods at class level, after your variables but before initState()

  double _getLatestRateValue(dynamic rateInfo) {
    if (rateInfo == null) return 0.0;

    if (rateInfo is Map<String, dynamic>) {
      return double.tryParse(rateInfo['rate']?.toString() ?? '0') ?? 0.0;
    } else if (rateInfo is List && rateInfo.isNotEmpty) {
      final firstItem = rateInfo[0];
      if (firstItem is Map<String, dynamic>) {
        return double.tryParse(firstItem['rate']?.toString() ?? '0') ?? 0.0;
      }
    }
    return 0.0;
  }

  String _getEffectiveDate(dynamic rateInfo) {
    if (rateInfo == null) return '';

    if (rateInfo is Map<String, dynamic>) {
      return rateInfo['effective_date']?.toString() ?? '';
    } else if (rateInfo is List && rateInfo.isNotEmpty) {
      final firstItem = rateInfo[0];
      if (firstItem is Map<String, dynamic>) {
        return firstItem['effective_date']?.toString() ?? '';
      }
    }
    return '';
  }

  bool _isAfterEffectiveDate(dynamic rateInfo) {
    if (rateInfo == null) return false;

    String effectiveDate = _getEffectiveDate(rateInfo);
    if (effectiveDate.isEmpty) return false;

    try {
      DateTime effectiveDateParsed = DateTime.parse(effectiveDate);
      DateTime now = DateTime.now();
      DateTime nowDateOnly = DateTime(now.year, now.month, now.day);
      DateTime effectiveDateOnly = DateTime(effectiveDateParsed.year,
          effectiveDateParsed.month, effectiveDateParsed.day);

      return nowDateOnly.isAfter(effectiveDateOnly) ||
          nowDateOnly.isAtSameMomentAs(effectiveDateOnly);
    } catch (e) {
      print('Error parsing effective date: $e');
      return false;
    }
  }

  Future<void> _autoUpdateCurrentMonthRates() async {
    DateTime now = DateTime.now();

    for (var log in _unapprovedLogs) {
      DateTime logDate = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
      bool isFromCurrentMonth =
          logDate.year == now.year && logDate.month == now.month;

      if (isFromCurrentMonth) {
        final vendorId = log['vendor_id']?.toString();
        final latestRateInfo = vendorId != null ? _latestRates[vendorId] : null;

        if (latestRateInfo != null) {
          final latestRate = _getLatestRateValue(latestRateInfo);
          final currentRate =
              double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;

          if (latestRate != currentRate) {
            final logId = log['id'].toString();

            // Update the controller
            if (_fuelRateControllers.containsKey(logId)) {
              _fuelRateControllers[logId]?.text = latestRate.toString();
            }

            // Update the log data
            final logIndex =
                _logs.indexWhere((l) => l['id'].toString() == logId);
            if (logIndex != -1) {
              setState(() {
                _logs[logIndex]['fuel_rate'] = latestRate;
              });
            }
          }
        }
      }
    }
  }

  Future<void> _fetchLatestRatesForUnapprovedLogs() async {
    try {
      for (var log in _unapprovedLogs) {
        final vendorId = log['vendor_id']?.toString();
        if (vendorId != null && !_latestRates.containsKey(vendorId)) {
          final latestRate = await _rateApi.fetchAssignedFuelTypes(vendorId);
          if (mounted) {
            setState(() {
              _latestRates[vendorId] = latestRate;
            });
          }
        }
      }

      // After fetching all rates, auto-update current month logs
      await _autoUpdateCurrentMonthRates();
    } catch (e) {
      print('Error fetching latest rates: $e');
    }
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

        _applyFilters(); // Apply filters initially (show all)
      });
    } catch (e) {
      print('Error fetching logs: $e');
    }
  }

  final baseUrl = "https://msebackend02.sparklab.pk/api/supplylog";
  Future<void> updateFuelRate(String id, double newRate) async {
    final uri = Uri.parse('$baseUrl/edit/$id');

    try {
      final response = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fuel_rate': newRate}),
      );

      print('Fuel rate update response: ${response.statusCode}');
      print('Fuel rate update body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to update fuel rate');
      }
    } catch (e) {
      print('Error updating fuel rate: $e');
      throw Exception('Error updating fuel rate');
    }
  }

  Future<void> _loadRoleId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      roleId = prefs.getString('roleId');
    });
  }

  bool _isApproved(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  void _applyFilters() {
    final filtered = _logs.where((log) {
      DateTime logDate = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();

      bool matchesFromDate = _fromDate == null || !logDate.isBefore(_fromDate!);
      bool matchesToDate = _toDate == null || !logDate.isAfter(_toDate!);

      bool matchesLocation = _selectedLocation == null ||
          _selectedLocation == 'All' ||
          (log['location_description'] ?? 'Unknown Location') ==
              _selectedLocation;

      bool matchesVendor = _selectedVendor == null ||
          _selectedVendor == 'All' ||
          (log['vendor_description'] ?? 'Unknown Vendor') == _selectedVendor;

      return matchesFromDate &&
          matchesToDate &&
          matchesLocation &&
          matchesVendor;
    }).toList();

    setState(() {
      _approvedLogs =
          filtered.where((log) => _isApproved(log['isApproved'])).toList();
      _unapprovedLogs =
          filtered.where((log) => !_isApproved(log['isApproved'])).toList();
    });

    _fetchLatestRatesForUnapprovedLogs();
  }

  Future<void> _selectFromDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fromDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(_fromDate!)) {
          _toDate = null;
        }
      });
      _applyFilters();
    }
  }

  Future<void> _selectToDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _toDate ?? DateTime.now(),
      firstDate: _fromDate ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _toDate = picked;
      });
      _applyFilters();
    }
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

  Future<void> _deleteLog(String id) async {
    try {
      await _api.deleteSupplyLog(id);
      setState(() {
        _logs.removeWhere((log) => log['id'].toString() == id);
        _applyFilters();
      });
      showTopMessage(context, "Log deleted successfully");
    } catch (e) {
      showTopMessage(context, "Error deleting log: $e");
    }
  }

  Future<void> _toggleApproval(String id, bool currentStatus) async {
    setState(() {
      final logIndex = _logs.indexWhere((log) => log['id'].toString() == id);
      if (logIndex != -1) {
        _logs[logIndex]['isApproved'] = !currentStatus;
      }
      _applyFilters();
    });

    try {
      await _api.updateApprovalStatus(id, !currentStatus);

      showTopMessage(context, "Log approval status updated successfully");
    } catch (e) {
      setState(() {
        final logIndex = _logs.indexWhere((log) => log['id'].toString() == id);
        if (logIndex != -1) {
          _logs[logIndex]['isApproved'] = currentStatus;
        }
        _applyFilters();
      });

      showTopMessage(context, "Error updating approval: $e");
    }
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

  Widget _buildFilters() {
    return Padding(
      padding: EdgeInsets.all(14.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Help Button Row
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () => Support().openWhatsAppGroup(context),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/logo/whatsapp-logo.png', height: 4.h),
                  SizedBox(width: 2.w),
                  Text(
                    'Help',
                    style: TextStyle(
                      color: Colors.redAccent.shade400,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Date Filters Row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectFromDate(context),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'From Date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(_fromDate == null
                        ? 'Select Date'
                        : DateFormat('dd MMM yyyy').format(_fromDate!)),
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: InkWell(
                  onTap: () => _selectToDate(context),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'To Date',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(_toDate == null
                        ? 'Select Date'
                        : DateFormat('dd MMM yyyy').format(_toDate!)),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 10),

          // Dropdown Filters Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  value: _selectedLocation ?? 'All',
                  items: ['All', ..._locations]
                      .map((loc) => DropdownMenuItem(
                            value: loc,
                            child: Text(loc),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedLocation = val;
                    });
                    _applyFilters();
                  },
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Vendor',
                    border: OutlineInputBorder(),
                  ),
                  isExpanded: true,
                  value: _selectedVendor ?? 'All',
                  items: ['All', ..._vendors]
                      .map((vendor) => DropdownMenuItem(
                            value: vendor,
                            child: Text(vendor),
                          ))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedVendor = val;
                    });
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log, {required bool isApproved}) {
    final approvalStatus = _isApproved(log['isApproved']);
    final logId = log['id'].toString();
    final vendorId = log['vendor_id']?.toString();

    // Initialize controller if it doesn't exist
    if (!_fuelRateControllers.containsKey(logId)) {
      _fuelRateControllers[logId] =
          TextEditingController(text: log['fuel_rate']?.toString() ?? '0');
    }

    final latestRateInfo = vendorId != null ? _latestRates[vendorId] : null;

    final latestRate = _getLatestRateValue(latestRateInfo);
    final currentRate =
        double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;

    final hasNewRate = latestRateInfo != null && latestRate != currentRate;

    double _getDisplayRate(Map<String, dynamic> log) {
      final vendorId = log['vendor_id']?.toString();
      final latestRateInfo = vendorId != null ? _latestRates[vendorId] : null;

      if (latestRateInfo == null) {
        return double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;
      }

      final latestRate = _getLatestRateValue(latestRateInfo);
      final currentRate =
          double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;

      // Get log date and current date
      DateTime logDate = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
      DateTime now = DateTime.now();

      // Check if log is from current month
      bool isFromCurrentMonth =
          logDate.year == now.year && logDate.month == now.month;

      // For current month logs, automatically use new rate if available
      if (isFromCurrentMonth && latestRate != currentRate) {
        return latestRate;
      }

      // For previous month logs, use current rate (until manually updated)
      return currentRate;
    }

    // Updated method to check if we should show "New Rate Available"
    bool _shouldShowNewRateAvailable(Map<String, dynamic> log) {
      final vendorId = log['vendor_id']?.toString();
      final latestRateInfo = vendorId != null ? _latestRates[vendorId] : null;

      if (latestRateInfo == null) return false;

      final latestRate = _getLatestRateValue(latestRateInfo);
      final currentRate =
          double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0.0;

      // Only show if rates are different
      if (latestRate == currentRate) return false;

      // Get log date and current date
      DateTime logDate = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
      DateTime now = DateTime.now();

      // Check if log is from previous month
      bool isFromPreviousMonth = logDate.year < now.year ||
          (logDate.year == now.year && logDate.month < now.month);

      // Show "New Rate Available" only for previous month logs
      return isFromPreviousMonth;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: ListTile(
        title: Text(
          log['vendor_description'] ??
              'Vendor #${log['vendor_id'] ?? 'Unknown'}',
          overflow: TextOverflow.visible,
          softWrap: false,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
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
                Text('${log['vehicleweight'] ?? '-'} kg'),
              ],
            ),
            SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.grass, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    "Fuel Type ${log['fueltype_description'] ?? ''}",
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.monetization_on,
                    size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text(
                  'Rs ${formatAmount(double.tryParse(log['fuel_rate']?.toString() ?? '0') ?? 0)}',
                ),
              ],
            ),
            if (!isApproved && _shouldShowNewRateAvailable(log)) ...[
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(color: Colors.green.shade200),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.new_releases,
                            size: 16, color: Colors.green.shade700),
                        SizedBox(width: 4),
                        Text(
                          'New Rate Available:',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.green.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs ${formatAmount(latestRate)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                            fontSize: 14,
                          ),
                        ),
                        if (roleId == '17')
                          TextButton(
                            onPressed: () {
                              // Auto-fill the new rate
                              _fuelRateControllers[logId]?.text =
                                  latestRate.toString();

                              // Update the log data immediately
                              final logIndex = _logs.indexWhere(
                                  (l) => l['id'].toString() == logId);
                              if (logIndex != -1) {
                                setState(() {
                                  _logs[logIndex]['fuel_rate'] = latestRate;
                                });
                                _applyFilters(); // Refresh the filtered lists
                              }

                              // Trigger the onChanged callback manually
                              final controller = _fuelRateControllers[logId];
                              if (controller != null) {
                                // Set cursor to end of text
                                controller.selection =
                                    TextSelection.fromPosition(TextPosition(
                                        offset: controller.text.length));
                              }
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              minimumSize: Size(0, 0),
                            ),
                            child: Text(
                              'Use This Rate',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      'Effective: ${formatDate(_getEffectiveDate(latestRateInfo))}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.money, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Text('Rs ${formatAmount(_calculateTotalAmount([log]))}'),
              ],
            ),
            SizedBox(height: 4),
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
                            log['vehiclephoto'].toString(), "Vehicle Photo"),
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
        trailing: roleId == '13'
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () {
                      Get.to(() => AddSupplyLog(existingLog: log));
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('Confirm Delete'),
                          content: Text(
                              'Are you sure you want to delete this supply log?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Cancel'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red),
                              child: const Text("Delete",
                                  style: TextStyle(color: Colors.white)),
                              onPressed: () {
                                Navigator.pop(context);
                                _deleteLog(log['id'].toString());
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              )
            : roleId == '17'
                ? Switch(
                    value: approvalStatus,
                    activeColor: Colors.green,
                    onChanged: (value) async {
                      final paidAmount = double.tryParse(
                              log['paid_amount']?.toString() ?? '0') ??
                          0;

                      if (!value && paidAmount > 0) {
                        showTopMessage(context,
                            'Payment received from vendor. Unapproval not permitted',
                            isError: true);
                        return;
                      }

                      // Toggle approval status in DB or state
                      await _toggleApproval(
                          log['id'].toString(), approvalStatus);

                      // Show approval notification
                      await _notificationService.showApprovalNotification(
                        vendorName:
                            log['vendor_description'] ?? 'Unknown Vendor',
                        invoicenumber: log['invoicenumber'] ?? 'Unknown',
                        fuelRate: double.tryParse(
                                log['fuel_rate']?.toString() ?? '0') ??
                            0,
                        isApproved: approvalStatus,
                      );
                    },
                  )
                : null,
      ),
    );
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (var controller in _fuelRateControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: roleId == null
          ? Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFilters(),
                      SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Unapproved Transactions',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.redAccent,
                              ),
                            ),
                            Text(
                              'Rs ${formatAmount(_calculateTotalAmount(_unapprovedLogs))}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.redAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _unapprovedLogs.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              child: Text('No unapproved transactions.'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: _unapprovedLogs.length,
                              itemBuilder: (context, index) {
                                final log = _unapprovedLogs[index];
                                return _buildLogCard(log, isApproved: false);
                              },
                            ),
                      SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Approved Transactions',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text(
                              'Rs ${formatAmount(_calculateTotalAmount(_approvedLogs))}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _approvedLogs.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              child: Text('No approved transactions.'),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: _approvedLogs.length,
                              itemBuilder: (context, index) {
                                final log = _approvedLogs[index];
                                return _buildLogCard(log, isApproved: true);
                              },
                            ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
