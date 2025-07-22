import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Helper/showTopSnackBar.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/supplierledger.dart';
import '../../Api/whatsAppsupport.dart';
import '../../Helper/generatepdf.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class Ledger extends StatefulWidget {
  const Ledger({Key? key}) : super(key: key);

  @override
  _LedgerState createState() => _LedgerState();
}

class _LedgerState extends State<Ledger> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  ledgerApi ledApi = ledgerApi();

  List<Map<String, dynamic>> _allSupplyLogs = [];
  List<Map<String, dynamic>> _filteredSupplyLogs = [];
  // ignore: unused_field
  bool _isLoading = true;
  // ignore: unused_field
  String _error = '';

  // Filter variables
  String _selectedVendor = 'All';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  // Lists for filter dropdowns
  List<String> _vendors = ['All'];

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

      final logs = await ledApi.fetchSupplierLedger();
      setState(() {
        _allSupplyLogs = logs;
        _extractFilterOptions();
        _applyFilters();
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
    Set<String> vendorSet = {'All'};
    Set<String> locationSet = {'All'};

    for (var log in _allSupplyLogs) {
      if (log['vendor_description'] != null &&
          log['vendor_description'].toString().isNotEmpty) {
        vendorSet.add(log['vendor_description'].toString());
      }
      if (log['location_description'] != null &&
          log['location_description'].toString().isNotEmpty) {
        locationSet.add(log['location_description'].toString());
      }
    }

    setState(() {
      _vendors = vendorSet.toList();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
      // Vendor filter
      if (_selectedVendor != 'All' &&
          log['vendor_description'] != _selectedVendor) {
        return false;
      }

      // Date range filter
      if (_selectedStartDate != null || _selectedEndDate != null) {
        try {
          DateTime logDate = DateTime.parse(log['date']);
          if (_selectedStartDate != null &&
              logDate.isBefore(_selectedStartDate!)) {
            return false;
          }
          if (_selectedEndDate != null && logDate.isAfter(_selectedEndDate!)) {
            return false;
          }
        } catch (e) {
          // If parsing fails, skip the log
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
      _selectedVendor = 'All';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: "Ledger",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () => Support().openWhatsAppGroup(context),
                    borderRadius: BorderRadius.circular(2.w),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/logo/whatsapp-logo.png',
                          height: 4.h,
                        ),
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
                ],
              ),
              SizedBox(height: 1.h),
              _buildFilterSection(),
              // Supply Logs List
              if (_filteredSupplyLogs.isEmpty)
                Container(
                  padding: EdgeInsets.all(8.w),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 15.w, color: Colors.grey),
                      SizedBox(height: 2.h),
                      Text(
                        'No supplier ledger found',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Supplier Ledger (${_filteredSupplyLogs.length})',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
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
          ),
        ),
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
              Text(
                '${log['vendor_description'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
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
                'Clander:',
                style: TextStyle(fontSize: 14.sp),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 2.w),
              Text(
                '${formatDate(log['date'] ?? '')}',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['quantity']}',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['fueltype_description']}',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['fuel_rate'] ?? 'N/A'} Rs',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['value'] ?? 'N/A'} Rs',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['gst'] ?? 'N/A'} %',
                style: TextStyle(fontSize: 14.sp),
              ),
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
              Text(
                '${log['totalValue'] ?? 'N/A'} Rs',
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  print("Starting PDF generation...");
                  print("Log data: ${log.toString()}");

                  // Check if log data is valid
                  if (log == null || log.isEmpty) {
                    throw Exception("Log data is empty or null");
                  }

                  final pdf = await LedgerPDFGenerator.generateSingleLedgerPDF(
                    log,
                    openingBalance:
                        0.0, // Add your actual opening balance value here
                  );

                  print("PDF generated successfully, saving to file...");
                  final bytes = await pdf.save();

                  final directory = await getApplicationDocumentsDirectory();
                  print("Directory path: ${directory.path}");

                  // Create a more unique filename
                  final timestamp = DateTime.now().millisecondsSinceEpoch;
                  final invoiceNumber =
                      log['invoicenumber']?.toString() ?? 'unknown';
                  final filename = 'ledger_${invoiceNumber}_$timestamp.pdf';

                  final file = File('${directory.path}/$filename');
                  print("File path: ${file.path}");

                  await file.writeAsBytes(bytes);
                  print("File saved successfully");

                  showTopMessage(
                    context,
                    "PDF Generated Successfully",
                  );

                  // Attempt to open the file
                  final result = await OpenFile.open(file.path);
                  if (result.type != ResultType.done) {
                    print("Failed to open PDF: ${result.message}");
                    showTopMessage(
                        context,
                        isError: true,
                        "Failed to open PDF: ${result.message}");
                  }
                } catch (e, stackTrace) {
                  print("Error generating PDF: $e");
                  print("Stack trace: $stackTrace");
                  showTopMessage(
                      context,
                      isError: true,
                      "Failed to generate PDF: ${e.toString()}");
                }
              },
              icon: Icon(Icons.picture_as_pdf),
              label: Text('Save PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
              ),
            ),
          ])
        ],
      ),
    );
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
              Text(
                'Filters',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _resetFilters,
                child: Text(
                  'Reset All',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),

          // Vendor Filter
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
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedVendor = value!;
                    });
                    _applyFilters();
                  },
                  items: _vendors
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

          // Date Range Filter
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
}
