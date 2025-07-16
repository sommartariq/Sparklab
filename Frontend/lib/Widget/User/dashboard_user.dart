import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/supplylog.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class DashboardUser extends StatefulWidget {
  const DashboardUser({Key? key}) : super(key: key);

  @override
  _DashboardUserState createState() => _DashboardUserState();
}

class _DashboardUserState extends State<DashboardUser> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SupplylogApi _supplylogApi = SupplylogApi();

  List<Map<String, dynamic>> _supplyLogs = [];
  bool _isLoading = true;

  int get totalLogs => _supplyLogs.length;

  int get uniqueVehicles =>
      _supplyLogs.map((e) => e['vehiclenumber']).toSet().length;

  int get uniqueVendors =>
      _supplyLogs.map((e) => e['vendor_id']).toSet().length;

  @override
  void initState() {
    super.initState();
    _loadSupplyLogs();
  }

  Future<void> _loadSupplyLogs() async {
    try {
      final logs = await _supplylogApi.fetchSupplyLog();
      setState(() {
        _supplyLogs = logs;
        _isLoading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() {
        _isLoading = false;
      });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: "Dashboard",
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Total Logs',
                          totalLogs.toString(),
                          Colors.blue,
                          Icons.inventory,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: _buildSummaryCard(
                          'Total Vehicles',
                          uniqueVehicles.toString(),
                          Colors.green,
                          Icons.local_shipping,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: _buildSummaryCard(
                          'Total Vendors',
                          uniqueVendors.toString(),
                          Colors.orange,
                          Icons.business,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Recent Logs Title
                  Text(
                    "Recent Supply Logs",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 2.h),

                  // Log List
                  Expanded(
                    child: ListView.separated(
                      itemCount: _supplyLogs.length,
                      separatorBuilder: (_, __) => Divider(),
                      itemBuilder: (context, index) {
                        final log = _supplyLogs[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              log['vendor_description']
                                      ?.toString()
                                      .substring(0, 1)
                                      .toUpperCase() ??
                                  '',
                            ),
                          ),
                          title: Text("Vendor: ${log['vendor_description']}"),
                          subtitle: Text(
                              "Vehicle: ${log['vehiclenumber']}\nLocation: ${log['location_description']}\nDate: ${formatDate(log['date'])}"),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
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
}
