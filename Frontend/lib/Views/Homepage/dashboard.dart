import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Api/fueltypes.dart';
import '../../Api/location.dart';
import '../../Api/register.dart';
import '../../Api/role.dart';
import '../../Api/vendor.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';
import '../../Widget/Homepage/dashboard_card.dart';
import '../../Widget/Homepage/dashboard_chart.dart';
import '../../Widget/Homepage/dashboard_info_column.dart';
import '../FuelType/view_fuel_type.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int totalUsers = 0;
  int totalVendors = 0;
  int totalLocations = 0;
  int totalRoles = 0;
  int totalFuelTypes = 0;
  double averageFuelRate = 0.0;
  int activeFuelCount = 0;
  int inactiveFuelCount = 0;
  List<Map<String, dynamic>> fuelList = [];

  @override
  void initState() {
    super.initState();
    loadDashboardCounts();
  }

  Future<void> loadDashboardCounts() async {
    final users = await AuthRegisterService().getUsers();
    final vendors = await VendorApiService().fetchVendors();
    final locations = await LoactionApiService().fetchLocations();
    final roles = await RoleApiService().fetchRoles();
    final fuels = await FueltypesApiService().fetchFuelTypes();

    double totalRate = 0;
    int activeCount = 0;

    for (var fuel in fuels) {
      if (fuel['active'] == 'Y') {
        totalRate += double.tryParse(fuel['rate']) ?? 0.0;
        activeCount++;
      }
    }

    setState(() {
      totalUsers = users?.length ?? 0;
      totalVendors = vendors.length;
      totalLocations = locations.length;
      totalRoles = roles.length;
      fuelList = fuels;
      totalFuelTypes = fuels.length;
      activeFuelCount = activeCount;
      inactiveFuelCount = fuels.length - activeCount;
      averageFuelRate = activeCount > 0 ? (totalRate / activeCount) : 0.0;
    });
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 4.w,
              runSpacing: 2.h,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/viewuser'),
                  child: DashboardCard(
                    icon: Icons.person,
                    title: 'Users',
                    count: totalUsers,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/vendor'),
                  child: DashboardCard(
                    icon: Icons.store,
                    title: 'Vendors',
                    count: totalVendors,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/location'),
                  child: DashboardCard(
                    icon: Icons.location_on,
                    title: 'Locations',
                    count: totalLocations,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/adminrole'),
                  child: DashboardCard(
                    icon: Icons.security,
                    title: 'Roles',
                    count: totalRoles,
                  ),
                ),
              ],
            ),

            SizedBox(height: 3.h),

            // Fuel Overview Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + View All
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Fuel Overview",
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const FuelTypesListScreen(),
                              ),
                            );
                          },
                          child: Text(
                            "View All",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 1.h),

                    // Summary info in row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        InfoColumnCard(
                          icon: Icons.grass,
                          label: "Total Fuel Types",
                          value: totalFuelTypes.toString(),
                          color: Colors.orange,
                        ),
                        InfoColumnCard(
                          icon: Icons.attach_money,
                          label: "Avg. Fuel Rate",
                          value: "Rs ${averageFuelRate.toStringAsFixed(2)}",
                          color: Colors.green,
                        ),
                      ],
                    ),

                    SizedBox(height: 3.h),

                    // Pie Chart centered
                    Center(
                      child: SizedBox(
                        height: 180,
                        child: FuelPieChart(
                          activeCount: activeFuelCount,
                          inactiveCount: inactiveFuelCount,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
