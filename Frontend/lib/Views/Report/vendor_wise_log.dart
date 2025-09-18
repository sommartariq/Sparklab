import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Api/ApiUrls.dart';
import 'package:mse_02/Helper/pdfDownload.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/supplylog.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';
import '../../Widget/Pdf/pdf.dart';

class VendorWiseLog extends StatefulWidget {
  const VendorWiseLog({Key? key}) : super(key: key);

  @override
  State<VendorWiseLog> createState() => _VendorWiseLogState();
}

class _VendorWiseLogState extends State<VendorWiseLog> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SupplylogApi _api = SupplylogApi();

  List<Map<String, dynamic>> _allSupplyLogs = [];
  List<Map<String, dynamic>> _filteredSupplyLogs = [];
  // ignore: unused_field
  bool _isLoading = true;
  // ignore: unused_field
  String _error = '';

  // Filter variables
  String _selectedVendor = 'Select Vendor';
  String _selectedLocation = 'All';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  // Lists for filter dropdowns
  List<String> _vendors = ['Select Vendor'];
  List<String> _locations = ['All'];

  @override
  void initState() {
    super.initState();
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

      final logs = await _api.fetchSupplyLog();

      setState(() {
        _allSupplyLogs = logs;
        _extractFilterOptions();
        _applyFilters(); // <- will filter with _selectedStartDate/_selectedEndDate
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load supply logs: $e';
        _isLoading = false;
      });
    }
  }

  void _extractFilterOptions() {
    Set<String> vendorSet = {'Select Vendor'};
    Set<String> locationSet = {'All'};

    for (var log in _allSupplyLogs) {
      if (log['vendor_description'] != null && log['vendor_description'].toString().isNotEmpty) {
        vendorSet.add(log['vendor_description'].toString());
      }
      if (log['location_description'] != null && log['location_description'].toString().isNotEmpty) {
        locationSet.add(log['location_description'].toString());
      }
    }

    setState(() {
      _vendors = vendorSet.toList();
      _locations = locationSet.toList();
    });
  }

  // void _applyFilters() {
  //   List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
  //     // Vendor filter
  //     if (_selectedVendor != 'Select Vendor' && log['vendor_description'] != _selectedVendor) {
  //       return false;
  //     }
  //
  //     // Location filter
  //     if (_selectedLocation != 'All' && log['location_description'] != _selectedLocation) {
  //       return false;
  //     }
  //
  //     // Date range filter
  //     if (_selectedStartDate != null || _selectedEndDate != null) {
  //       try {
  //         DateTime logDate = DateTime.parse(log['date']);
  //         if (_selectedStartDate != null && logDate.isBefore(_selectedStartDate!)) {
  //           return false;
  //         }
  //         if (_selectedEndDate != null && logDate.isAfter(_selectedEndDate!)) {
  //           return false;
  //         }
  //       } catch (e) {
  //         // If parsing fails, skip the log
  //         return false;
  //       }
  //     }
  //
  //     return true;
  //   }).toList();
  //
  //   setState(() {
  //     _filteredSupplyLogs = filtered;
  //   });
  // }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
      // Vendor filter
      if (_selectedVendor != 'Select Vendor') {
        final vendor = log['vendor_description']?.toString().trim() ?? '';
        if (vendor.isEmpty || vendor != _selectedVendor) {
          return false;
        }
      }

      // Location filter
      if (_selectedLocation != 'All') {
        final location = log['location_description']?.toString().trim() ?? '';
        if (location.isEmpty || location != _selectedLocation) {
          return false;
        }
      }

      if (_selectedStartDate != null || _selectedEndDate != null) {
        try {
          if (log['date'] == null || log['date'].toString().isEmpty) {
            return true;
          }
          DateTime logDate = DateTime.parse(log['date']);
          if (_selectedStartDate != null && logDate.isBefore(_selectedStartDate!)) {
            return false;
          }
          if (_selectedEndDate != null && logDate.isAfter(_selectedEndDate!)) {
            return false;
          }
        } catch (e) {
          return true;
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

  // String formatDate(String isoDate) {
  //   try {
  //     final DateTime parsedDate = DateTime.parse(isoDate).add(Duration(days: 1));
  //     return DateFormat('dd MMM yyyy').format(parsedDate);
  //   } catch (_) {
  //     return isoDate;
  //   }
  // }

  void _resetFilters() {
    setState(() {
      _selectedVendor = 'Select Vendor';
      _selectedLocation = 'All';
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

          // // Location Filter
          // Column(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     Text('Location:',
          //         style:
          //             TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
          //     SizedBox(height: 1.h),
          //     Container(
          //       width: double.infinity,
          //       padding: EdgeInsets.symmetric(horizontal: 3.w),
          //       decoration: BoxDecoration(
          //         border: Border.all(color: Colors.grey.shade300),
          //         borderRadius: BorderRadius.circular(2.w),
          //       ),
          //       child: DropdownButton<String>(
          //         value: _selectedLocation,
          //         isExpanded: true,
          //         underline: const SizedBox(),
          //         onChanged: (value) {
          //           setState(() {
          //             _selectedLocation = value!;
          //           });
          //           _applyFilters();
          //         },
          //         items: _locations
          //             .map((location) => DropdownMenuItem(
          //                   value: location,
          //                   child: Text(location,
          //                       style: TextStyle(fontSize: 14.sp)),
          //                 ))
          //             .toList(),
          //       ),
          //     ),
          //   ],
          // ),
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
                '${log['vendor_description'] ?? 'N/A'}',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Text(
                'Location:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  '${log['location_description'] ?? 'N/A'}',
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
                'Invoice #:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  '${log['invoicenumber']}',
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
                'Quantity:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['quantity']}', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Fuel Type:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['fueltype_description']}', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Fuel Rate:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['fuel_rate'] ?? 'N/A'} Rs', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Value (exludes gst):',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['value'] ?? 'N/A'} Rs', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'GST %:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['gst'] ?? 'N/A'} %', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Text(
                'Total Value (includes gst):',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text('${log['totalValue'] ?? 'N/A'} Rs', style: TextStyle(fontSize: 14.sp)),
            ],
          ),
          SizedBox(height: 0.5.h),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Invoice Button (Always show)
              GestureDetector(
                onTap: () => Pdf(log: log).downloadInvoicePdf(context, log),
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(2.w),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long, color: Colors.red.shade600, size: 5.w),
                      SizedBox(width: 1.w),
                      Text(
                        'Invoice',
                        style: TextStyle(color: Colors.red.shade600, fontSize: 10.sp, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(width: 2.w),

              if (log['invoicepdf'] != null && log['invoicepdf'].toString().isNotEmpty)
                GestureDetector(
                  onTap: () async {
                    if (log['invoicepdf'] != null && log['invoicepdf'].toString().isNotEmpty) {
                      String url = "${ApiUrls.files}${log["invoicepdf"]}";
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

              if (log['invoiceimage'] != null && log['invoiceimage'].toString().isNotEmpty)
                GestureDetector(
                  onTap: () async {
                    if (log['invoiceimage'] != null && log['invoiceimage'].toString().isNotEmpty) {
                      String url = "${ApiUrls.files}${log["invoiceimage"]}";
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
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No image available")));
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
                          style: TextStyle(color: Colors.blue.shade600, fontSize: 10.sp, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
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
      appBar: MyAppBar(scaffoldKey: _scaffoldKey, title: "Supply Log"),
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 2.h),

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
                      'Please select a vendor to view supply logs',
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
                      'No supply logs found',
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
                          'Supply Logs (${_filteredSupplyLogs.length})',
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

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
