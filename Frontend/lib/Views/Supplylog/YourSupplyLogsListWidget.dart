import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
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
      final weight = double.tryParse(log['quantity']?.toString() ?? '0') ?? 0.0;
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

  Widget _buildImageWidget(
      BuildContext context, String? imagePath, String label) {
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

    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12)),
        SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => Dialog(
                insetPadding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Show loading while image is fetched
                    Image.network(
                      imageUrl,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red),
                              SizedBox(height: 8),
                              Text("Failed to load image",
                                  style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(label,
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                Icons.image,
                size: 40,
                color: Colors.grey[800],
              ),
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
    final logId = log['id'].toString();

    // Initialize controller if it doesn't exist
    if (!_fuelRateControllers.containsKey(logId)) {
      _fuelRateControllers[logId] =
          TextEditingController(text: log['fuel_rate']?.toString() ?? '0');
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
                  Text(
                    'Location:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text(log['location_description'] ??
                      'Location #${log['location_id'] ?? 'Unknown'}'),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Date:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text(formatDate(log['date'] ?? '')),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Invoice #:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text(log['invoicenumber'] ?? 'Unknown Vehicle'),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Quantity:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text('${log['quantity'] ?? 'N/A'}'),
                ],
              ),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fuel Type:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      "${log['fueltype_description'] ?? ''}",
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Rate:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Rs ${log['fuel_rate']?.toString() ?? '0'}',
                  ),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Total Amount:',
                    style: TextStyle(fontSize: 14.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: 8),
                  Text('Rs ${_calculateTotalAmount([log])}'),
                ],
              ),
              SizedBox(height: 4),
              if ((log['vehiclephoto']?.toString().isNotEmpty ?? false) ||
                  (log['invoicepdf']?.toString().isNotEmpty ?? false))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      if (log['vehiclephoto'] != null &&
                          log['vehiclephoto'].toString().isNotEmpty)
                        Expanded(
                          child: _buildImageWidget(
                              context, log['vehiclephoto'], "Invoice Photo"),
                        ),
                      if (log['invoicepdf'] != null &&
                          log['invoicepdf'].toString().isNotEmpty)
                        Expanded(
                          child: Column(
                            children: [
                              Text("Invoice PDF",
                                  style: TextStyle(fontSize: 12)),
                              SizedBox(height: 4),
                              GestureDetector(
                                onTap: () async {
                                  final status =
                                      await Permission.storage.request();
                                  if (status.isGranted) {
                                    try {
                                      final pdfUrl =
                                          imageBaseUrl + log['invoicepdf'];
                                      final fileName = pdfUrl.split('/').last;
                                      final response =
                                          await http.get(Uri.parse(pdfUrl));

                                      if (response.statusCode == 200) {
                                        Directory? directory;

                                        if (Platform.isAndroid) {
                                          directory =
                                              await getExternalStorageDirectory();

                                          if (directory != null) {
                                            final downloadsDir = Directory(
                                                '${directory.path}/Download');
                                            if (!await downloadsDir.exists()) {
                                              await downloadsDir.create(
                                                  recursive: true);
                                            }
                                            directory = downloadsDir;
                                          }
                                        } else if (Platform.isIOS) {
                                          directory =
                                              await getApplicationDocumentsDirectory();
                                        }

                                        if (directory != null) {
                                          final filePath =
                                              '${directory.path}/$fileName';
                                          final file = File(filePath);
                                          await file
                                              .writeAsBytes(response.bodyBytes);

                                          // Open the file
                                          final result =
                                              await OpenFile.open(filePath);
                                          if (result.type != ResultType.done) {
                                            showTopMessage(
                                                context, "Could not open file",
                                                isError: true);
                                          }
                                        } else {
                                          showTopMessage(context,
                                              "Could not access storage",
                                              isError: true);
                                        }
                                      } else {
                                        showTopMessage(
                                            context, "Failed to download PDF",
                                            isError: true);
                                      }
                                    } catch (e) {
                                      showTopMessage(context, "Error: $e",
                                          isError: true);
                                    }
                                  } else {
                                    showTopMessage(
                                        context, "Storage permission denied",
                                        isError: true);
                                  }
                                },
                                child: Container(
                                  height: 80,
                                  width: 80,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.picture_as_pdf, size: 40),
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
          trailing: Row(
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
          )),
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
                              'Approved Transactions',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            Text(
                              'Rs ${formatAmount(_calculateTotalAmount(_unapprovedLogs))}',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _unapprovedLogs.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              child: Text('No Approved transactions.'),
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
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
