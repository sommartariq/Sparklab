import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mse_02/Api/ApiUrls.dart';
import 'package:mse_02/Api/vendor.dart';
import 'package:mse_02/Helper/imageDownload.dart';
import 'package:mse_02/Helper/pdfDownload.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';
import '../Api/Payment.dart';
import '../Helper/showTopSnackBar.dart';

class PaymentLog extends StatefulWidget {
  const PaymentLog({Key? key}) : super(key: key);

  @override
  State<PaymentLog> createState() => _PaymentLogState();
}

class _PaymentLogState extends State<PaymentLog> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final PaymentlogApi _api = PaymentlogApi();
  final VendorApiService _vendorApiService = VendorApiService();

  List<Map<String, dynamic>> _allSupplyLogs = [];
  List<Map<String, dynamic>> _filteredSupplyLogs = [];
  bool _isLoading = true;
  String _error = '';

  // Filter variables
  String _selectedVendor = 'Select Vendor';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  // Lists for filter dropdowns
  List<String> _vendors = ['Select Vendor'];

  // Function to fetch vendors from backend API and update dropdown
  Future<void> _loadVendors() async {
    try {
      final vendors = await _vendorApiService.fetchVendors();

      setState(() {
        _vendors = ['Select Vendor', ...vendors.map((v) => v['description'].toString())];
      });
    } catch (e) {
      // If API call fails, log error and keep only 'Select Vendor'
      print('Error fetching vendors: $e');
      setState(() {
        _vendors = ['Select Vendor'];
      });
    }
  }

  final String imageBaseUrl = '${ApiUrls.baseUrl}uploads/';

  Future<void> showLoaderDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(child: Text(message)),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();

    _loadVendors();

    DateTime now = DateTime.now();
    _selectedStartDate = DateTime(now.year, 1, 1);
    _selectedEndDate = now;

    _fetchSupplyLogs();
  }

  Future<void> _fetchSupplyLogs() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      print('Fetching payment logs...');
      final logs = await _api.fetchPaymentLog();
      print('Received ${logs.length} logs');
      print('First log: ${logs.isNotEmpty ? logs.first : 'No logs'}');

      setState(() {
        _allSupplyLogs = logs;
        _extractFilterOptions();
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching logs: $e');
      setState(() {
        _error = 'Failed to load payment logs: $e';
        _isLoading = false;
      });
    }
  }

  // void _extractFilterOptions() {
  //   Set<String> vendorSet = {'Select Vendor'};
  //
  //   for (var log in _allSupplyLogs) {
  //     // Use 'vendor' field from API instead of 'vendor_description'
  //     if (log['vendor'] != null && log['vendor'].toString().isNotEmpty) {
  //       vendorSet.add(log['vendor'].toString());
  //     }
  //   }
  //
  //   setState(() {
  //     _vendors = vendorSet.toList();
  //   });
  // }

  void _extractFilterOptions() {
    Set<String> vendorSet = _vendors.toSet();
    for (var log in _allSupplyLogs) {
      if (log['vendor'] != null && log['vendor'].toString().isNotEmpty) {
        vendorSet.add(log['vendor'].toString());
      }
    }
    setState(() {
      _vendors = vendorSet.toList();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
      // 🔹 Vendor filter
      if (_selectedVendor != 'Select Vendor' &&
          log['vendor']?.trim().toLowerCase() != _selectedVendor.trim().toLowerCase()) {
        return false;
      }

      // 🔹 Date filter
      if (_selectedStartDate != null || _selectedEndDate != null) {
        try {
          // Format parser according to API response (DD MMM YYYY)
          DateFormat inputFormat = DateFormat("dd MMM yyyy");
          DateTime logDate = inputFormat.parse(log['date']).toLocal();

          DateTime start = _selectedStartDate?.toLocal() ?? DateTime(2000);
          DateTime end = _selectedEndDate?.toLocal() ?? DateTime(2100);

          if (logDate.isBefore(start) || logDate.isAfter(end)) {
            return false;
          }
        } catch (e) {
          print("⚠️ Date parse failed for log: ${log['date']}");
          return false;
        }
      }

      return true;
    }).toList();

    setState(() {
      _filteredSupplyLogs = filtered;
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

  void _resetFilters() {
    setState(() {
      _selectedVendor = 'Select Vendor';
      _selectedStartDate = null;
      _selectedEndDate = null;
    });
    _applyFilters();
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

  Widget _buildFilterSection() {
    return Container(
      padding: EdgeInsets.all(4.w),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: _resetFilters,
                child: Text(
                  'Reset All',
                  style: TextStyle(color: Colors.blue, fontSize: 14.sp),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Vendor Filter
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vendor:',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
              ),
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
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedVendor = value!;
                    });
                    _applyFilters();
                  },
                  items: _vendors
                      .map(
                        (vendor) => DropdownMenuItem(
                          value: vendor,
                          child: Text(vendor, style: TextStyle(fontSize: 14.sp)),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Date Range Filter
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From Date:',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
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
                              ? DateFormat('yyyy-MM-dd').format(_selectedStartDate!)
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
                    Text(
                      'To Date:',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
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
                          _selectedEndDate != null ? DateFormat('yyyy-MM-dd').format(_selectedEndDate!) : 'Select Date',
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

  Widget _buildImageWidget(BuildContext context, String? imagePath, String label) {
    if (imagePath == null || imagePath.isEmpty) {
      return Column(
        children: [
          Text(label, style: TextStyle(fontSize: 12)),
          SizedBox(height: 4),
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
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
                    Image.network(
                      imageUrl,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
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
                              Text("Failed to load image", style: TextStyle(color: Colors.red)),
                            ],
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
            child: Center(child: Icon(Icons.image, size: 40, color: Colors.grey[800])),
          ),
        ),
      ],
    );
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();

      if (androidInfo >= 33) {
        return true;
      } else if (androidInfo >= 30) {
        var status = await Permission.manageExternalStorage.status;
        if (!status.isGranted) {
          status = await Permission.manageExternalStorage.request();
        }
        return status.isGranted;
      } else {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }
        return status.isGranted;
      }
    }
    return true;
  }

  Future<int> _getAndroidVersion() async {
    try {
      return Platform.version.contains('API') ? int.parse(Platform.version.split('API ')[1].split(')')[0]) : 30;
    } catch (e) {
      return 30;
    }
  }

  Future<void> _downloadPDF(String pdfPath) async {
    try {
      final hasPermission = await _requestStoragePermission();

      if (!hasPermission) {
        showTopMessage(context, "Storage permission is required to download files", isError: true);
        return;
      }

      final pdfUrl = imageBaseUrl + pdfPath;
      final fileName = pdfPath.split('/').last;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(children: [CircularProgressIndicator(), SizedBox(width: 16), Text("Downloading PDF...")]),
        ),
      );

      final response = await http.get(Uri.parse(pdfUrl));
      Navigator.pop(context);

      if (response.statusCode == 200) {
        Directory? directory;

        if (Platform.isAndroid) {
          final androidVersion = await _getAndroidVersion();

          if (androidVersion >= 30) {
            directory = await getExternalStorageDirectory();
            if (directory != null) {
              final downloadsDir = Directory('${directory.path}/Downloads');
              if (!await downloadsDir.exists()) {
                await downloadsDir.create(recursive: true);
              }
              directory = downloadsDir;
            }
          } else {
            try {
              directory = Directory('/storage/emulated/0/Download');
              if (!await directory.exists()) {
                directory = await getExternalStorageDirectory();
              }
            } catch (e) {
              directory = await getExternalStorageDirectory();
            }
          }
        } else if (Platform.isIOS) {
          directory = await getApplicationDocumentsDirectory();
        }

        if (directory != null) {
          final filePath = '${directory.path}/$fileName';
          final file = File(filePath);
          await file.writeAsBytes(response.bodyBytes);

          showTopMessage(context, "PDF downloaded successfully");

          final result = await OpenFile.open(filePath);
          if (result.type != ResultType.done) {
            showTopMessage(context, "PDF saved but could not be opened automatically", isError: false);
          }
        } else {
          showTopMessage(context, "Could not access storage directory", isError: true);
        }
      } else {
        showTopMessage(context, "Failed to download PDF: Server returned ${response.statusCode}", isError: true);
      }
    } catch (e) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      showTopMessage(context, "Error downloading PDF: $e", isError: true);
      print('PDF download error: $e');
    }
  }

  Widget _buildSupplyLogCard(Map<String, dynamic> log) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3.w),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 3, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${log['vendor'] ?? 'N/A'}',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Text(
                'Date:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${formatDate(log['date'] ?? '')}', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Cheque #:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  '${log['chequeno'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 14.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Cheque Amount:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  '${log['chequeamount'] ?? 'N/A'}',
                  style: TextStyle(fontSize: 14.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          // Images and PDF section
          if ((log['chequeimage']?.toString().isNotEmpty ?? false) ||
              (log['chequepdf']?.toString().isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (log['chequepdf'] != null && log['chequepdf'].toString().isNotEmpty)
                    GestureDetector(
                      onTap: () async {
                        if (log['chequepdf'] != null && log['chequepdf'].toString().isNotEmpty) {
                          String url = "${ApiUrls.files}${log["chequepdf"]}";
                          await downloadAndOpenPdf(url, context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No PDF available")));
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(2.w),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.picture_as_pdf, color: Colors.green, size: 5.w),
                            SizedBox(width: 1.w),
                            Text(
                              'PDF',
                              style: TextStyle(color: Colors.green, fontSize: 10.sp, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),

                  SizedBox(width: 2.w),

                  if (log['chequeimage'] != null && log['chequeimage'].toString().isNotEmpty)
                    GestureDetector(
                      onTap: () async {
                        if (log['chequeimage'] != null && log['chequeimage'].toString().isNotEmpty) {
                          String url = "${ApiUrls.files}${log["chequeimage"]}";
                          print(url);

                          // Loader show
                          showDialog(
                            barrierColor: Colors.black,
                            context: context,
                            builder: (_) => Dialog(
                              insetPadding: EdgeInsets.all(16),
                              child: Image.network(
                                url,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            value: loadingProgress.expectedTotalBytes != null
                                                ? loadingProgress.cumulativeBytesLoaded /
                                                      loadingProgress.expectedTotalBytes!
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Padding(
                                    padding: const EdgeInsets.all(20.0),
                                    child: Column(
                                      children: [
                                        Icon(Icons.error_outline, color: Colors.red),
                                        SizedBox(height: 8),
                                        Text("Failed to load image", style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(content: Text("No image available")));
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(2.w),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.image, color: Colors.blue.shade600, size: 5.w),
                            SizedBox(width: 1.w),
                            Text(
                              'Image',
                              style: TextStyle(
                                color: Colors.blue.shade600,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // child: Row(
              //   children: [
              //     // Cheque Image - using 'chequeimage' from API
              //     if (log['chequeimage'] != null && log['chequeimage'].toString().isNotEmpty)
              //       Expanded(child: _buildImageWidget(context, log['chequeimage'], "Cheque Photo")),
              //
              //     // Cheque PDF - using 'chequepdf' from API
              //     if (log['chequepdf'] != null && log['chequepdf'].toString().isNotEmpty)
              //       Expanded(
              //         child: Column(
              //           children: [
              //             Text("Cheque PDF", style: TextStyle(fontSize: 12)),
              //             SizedBox(height: 4),
              //             GestureDetector(
              //               onTap: () => _downloadPDF(log['chequepdf']),
              //               child: Container(
              //                 height: 80,
              //                 width: 80,
              //                 decoration: BoxDecoration(
              //                   color: Colors.grey[300],
              //                   borderRadius: BorderRadius.circular(8),
              //                 ),
              //                 child: Icon(Icons.picture_as_pdf, size: 40),
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),
              //   ],
              // ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(scaffoldKey: _scaffoldKey, title: "Payment Logs"),
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 2.h),

            // Show error message if any
            if (_error.isNotEmpty)
              Container(
                padding: EdgeInsets.all(4.w),
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(2.w),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _error,
                  style: TextStyle(color: Colors.red, fontSize: 14.sp),
                ),
              ),

            // Loading indicator
            if (_isLoading)
              Container(
                padding: EdgeInsets.all(8.w),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              // Filters Section
              _buildFilterSection(),

              if (_selectedVendor == 'Select Vendor')
                Container(
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: [
                      Icon(Icons.info_outline, size: 15.w, color: Colors.grey),
                      SizedBox(height: 2.h),
                      Text(
                        'Please select a vendor to view payment logs',
                        style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              else if (_filteredSupplyLogs.isEmpty)
                Container(
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 15.w, color: Colors.grey),
                      SizedBox(height: 2.h),
                      Text(
                        'No Payment logs found',
                        style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Payment Logs (${_filteredSupplyLogs.length})',
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredSupplyLogs.length,
                      itemBuilder: (context, index) {
                        return _buildSupplyLogCard(_filteredSupplyLogs[index]);
                      },
                    ),
                  ],
                ),
            ],

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
