import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:intl/intl.dart';

import '../../Api/supplylog.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class DashboardCEO extends StatefulWidget {
  const DashboardCEO({super.key});

  @override
  State<DashboardCEO> createState() => _DashboardCEOState();
}

class _DashboardCEOState extends State<DashboardCEO> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SupplylogApi _api = SupplylogApi();

  List<Map<String, dynamic>> _allSupplyLogs = [];
  List<Map<String, dynamic>> _filteredSupplyLogs = [];
  // ignore: unused_field
  bool _isLoading = true;
  // ignore: unused_field
  String _error = '';

  // Filter variables
  String _selectedVendor = 'All';
  String _selectedLocation = 'All';
  String _selectedApprovalStatus = 'All';
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;

  // Summary data
  int _totalLogs = 0;
  int _approvedLogs = 0;
  int _unapprovedLogs = 0;

  // Lists for filter dropdowns
  List<String> _vendors = ['All'];
  List<String> _locations = ['All'];

  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    _selectedStartDate = DateTime(now.year, now.month, 1);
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

  void _updateSummaryData() {
    _totalLogs = _filteredSupplyLogs.length;
    _approvedLogs =
        _filteredSupplyLogs.where((log) => log['isApproved'] == true).length;
    _unapprovedLogs =
        _filteredSupplyLogs.where((log) => log['isApproved'] == false).length;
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
      _locations = locationSet.toList();
    });
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = _allSupplyLogs.where((log) {
      // Vendor filter
      if (_selectedVendor != 'All' &&
          log['vendor_description'] != _selectedVendor) {
        return false;
      }

      // Location filter
      if (_selectedLocation != 'All' &&
          log['location_description'] != _selectedLocation) {
        return false;
      }

      // Approval status filter
      if (_selectedApprovalStatus != 'All') {
        bool isApproved = log['isApproved'] == true;
        if (_selectedApprovalStatus == 'Approved' && !isApproved) return false;
        if (_selectedApprovalStatus == 'Unapproved' && isApproved) return false;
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
          // If date parsing fails, include the log
        }
      }

      return true;
    }).toList();

    // 👉 Sort to show Unapproved logs first
    filtered.sort((a, b) {
      bool aApproved = a['isApproved'] == true;
      bool bApproved = b['isApproved'] == true;

      if (aApproved == bApproved) return 0;
      return aApproved ? 1 : -1; // unapproved first
    });

    setState(() {
      _filteredSupplyLogs = filtered;
      _updateSummaryData();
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
      _selectedLocation = 'All';
      _selectedApprovalStatus = 'All';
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

  Widget _buildSummaryCard(
      String title, String value, Color color, IconData icon) {
    return Container(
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
              Icon(icon, color: color, size: 6.w),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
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

          // Location Filter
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
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedLocation = value!;
                    });
                    _applyFilters();
                  },
                  items: _locations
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

          // Approval Status Filter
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
                  value: _selectedApprovalStatus,
                  isExpanded: true,
                  underline: const SizedBox(),
                  onChanged: (value) {
                    setState(() {
                      _selectedApprovalStatus = value!;
                    });
                    _applyFilters();
                  },
                  items: ['All', 'Approved', 'Unapproved']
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
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: log['isApproved']
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: Text(
                  log['isApproved'] ? 'Approved' : 'UnApproved',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: log['isApproved']
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Icon(Icons.location_on, size: 4.w, color: Colors.grey),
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
              Icon(Icons.calendar_today, size: 4.w, color: Colors.grey),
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
              Icon(Icons.directions_car, size: 4.w, color: Colors.grey),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  '${log['vehiclenumber']}',
                  style: TextStyle(fontSize: 14.sp),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Icon(Icons.scale, size: 4.w, color: Colors.grey),
              SizedBox(width: 2.w),
              Text(
                '${log['vehicleweight']} kg',
                style: TextStyle(fontSize: 14.sp),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Icon(Icons.grass, size: 4.w, color: Colors.grey),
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
              Icon(Icons.attach_money, size: 4.w, color: Colors.grey),
              SizedBox(width: 2.w),
              Text(
                '${log['fuel_rate']}',
                style: TextStyle(fontSize: 14.sp),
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
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: "Dashboard",
      ),
      backgroundColor: Colors.grey.shade50,
      body: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 2.h),

            // Summary Cards
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      'Total Logs',
                      _totalLogs.toString(),
                      Colors.blue,
                      Icons.inventory,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: _buildSummaryCard(
                      'App.Logs',
                      _approvedLogs.toString(),
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: _buildSummaryCard(
                      'UnApp.Logs',
                      _unapprovedLogs.toString(),
                      Colors.orange,
                      Icons.pending,
                    ),
                  ),
                ],
              ),
            ),

            // Filters Section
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
                      'No supply logs found',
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
                          'Supply Logs (${_filteredSupplyLogs.length})',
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

            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
