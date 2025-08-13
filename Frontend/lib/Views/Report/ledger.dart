import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Helper/showTopSnackBar.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/Payment.dart';
import '../../Api/supplierledger.dart';
import '../../Api/whatsAppsupport.dart';
import '../../Helper/generatepdf.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class Ledger extends StatefulWidget {
  const Ledger({super.key});

  @override
  _LedgerState createState() => _LedgerState();
}

class _LedgerState extends State<Ledger> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  ledgerApi ledApi = ledgerApi();
  PaymentlogApi paymentEntries = PaymentlogApi();

  List<Map<String, dynamic>> _allSupplyLogs = [];
  List<Map<String, dynamic>> _filteredSupplyLogs = [];
  bool _isLoading = true;
  String _error = '';

  String _selectedVendor = 'Select Vendor';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  List<String> _vendors = ['Select Vendor'];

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
        _error = 'Failed to Supplier Ledger logs: $e';
        _isLoading = false;
      });
    }
  }

  void _extractFilterOptions() {
    Set<String> vendorSet = {'Select Vendor'};

    for (var log in _allSupplyLogs) {
      if (log['vendor_description'] != null &&
          log['vendor_description'].toString().isNotEmpty) {
        vendorSet.add(log['vendor_description'].toString());
      }
    }

    setState(() {
      _vendors = vendorSet.toList();
    });
  }

  void _applyFilters() {
    if (_selectedVendor == 'Select Vendor') {
      setState(() {
        _filteredSupplyLogs = [];
      });
      return;
    }

    List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
      if (_selectedVendor != 'Select Vendor' &&
          log['vendor_description'] != _selectedVendor) {
        return false;
      }

      if (_selectedStartDate != null || _selectedEndDate != null) {
        try {
          DateTime logDate = DateTime.parse(log['date']).toLocal();

          // Convert log date to date only (without time) for comparison
          DateTime logDateOnly =
              DateTime(logDate.year, logDate.month, logDate.day);

          DateTime? startDateOnly = _selectedStartDate != null
              ? DateTime(_selectedStartDate!.year, _selectedStartDate!.month,
                  _selectedStartDate!.day)
              : null;

          DateTime? endDateOnly = _selectedEndDate != null
              ? DateTime(_selectedEndDate!.year, _selectedEndDate!.month,
                  _selectedEndDate!.day)
              : null;

          // Check if log date is before start date
          if (startDateOnly != null && logDateOnly.isBefore(startDateOnly)) {
            return false;
          }

          // Check if log date is after end date
          if (endDateOnly != null && logDateOnly.isAfter(endDateOnly)) {
            return false;
          }
        } catch (_) {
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

  /// Group logs by vendor
  Map<String, List<Map<String, dynamic>>> _groupedLogsByVendor() {
    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var log in _filteredSupplyLogs) {
      final vendor = log['vendor_description'] ?? 'Unknown';
      if (!grouped.containsKey(vendor)) {
        grouped[vendor] = [];
      }
      grouped[vendor]!.add(log);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final groupedLogs = _groupedLogsByVendor();
    final vendors = groupedLogs.keys.toList();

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
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.3,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 15.w, color: Colors.grey),
                        SizedBox(height: 2.h),
                        Text(
                          _selectedVendor == 'Select Vendor'
                              ? 'Please select a vendor to view ledger'
                              : 'No supplier ledger found',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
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
                      itemCount: vendors.length,
                      itemBuilder: (context, index) {
                        final vendor = vendors[index];
                        final vendorEntries = groupedLogs[vendor]!;
                        return _buildSupplyLogCardForVendor(
                            vendor, vendorEntries);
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

  Widget _buildSupplyLogCardForVendor(
      String vendor, List<Map<String, dynamic>> entries) {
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
          Text(
            vendor,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 1.h),
          ElevatedButton.icon(
            onPressed: () async {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  content: Row(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 20),
                      Text('Generating PDF...'),
                    ],
                  ),
                ),
              );

              try {
                final allPayments = await paymentEntries.fetchPaymentLog();

                final vendorPayments = allPayments.where((p) {
                  return p['vendor'] == vendor;
                }).toList();

                final pdf = await LedgerPDFGenerator.generateSingleLedgerPDF(
                  entries,
                  openingBalance: 0.0,
                  fromDate: _selectedStartDate,
                  toDate: _selectedEndDate,
                  payments: vendorPayments,
                );

                final bytes = await pdf.save();
                final directory = await getApplicationDocumentsDirectory();
                final timestamp = DateTime.now().millisecondsSinceEpoch;
                final filename = 'ledger_${vendor}_$timestamp.pdf';
                final file = File('${directory.path}/$filename');
                await file.writeAsBytes(bytes);

                Navigator.of(context).pop();

                showTopMessage(context, "PDF Generated Successfully");

                final result = await OpenFile.open(file.path);
                if (result.type != ResultType.done) {
                  showTopMessage(
                    context,
                    isError: true,
                    "Failed to open PDF: ${result.message}",
                  );
                }
              } catch (e) {
                Navigator.of(context).pop();
                showTopMessage(
                  context,
                  isError: true,
                  "Failed to generate PDF: ${e.toString()}",
                );
              }
            },
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Save PDF'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            ),
          ),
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
