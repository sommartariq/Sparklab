import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/RolePermission.dart';
import '../../Api/WhatsAppSupport.dart';
import '../../Api/login.dart';
import '../../Routes/routes.dart';
import '../DashboardRoutes.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: RolePermissionService().getCurrentUserRoleId(),
      builder: (context, roleSnapshot) {
        if (roleSnapshot.hasError) {
          return Drawer(
            width: 65.w,
            child: Center(child: Text('Error loading menu')),
          );
        }

        if (!roleSnapshot.hasData) {
          return Drawer(
            width: 65.w,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final String roleIdString = roleSnapshot.data!;
        final int roleId = int.tryParse(roleIdString) ?? 0;

        return FutureBuilder<List<String>>(
          future: RolePermissionService().getAllowedOptions(roleIdString),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Drawer(
                width: 65.w,
                child: Center(child: Text('Error loading menu')),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Drawer(
                width: 65.w,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final allowedOptions = snapshot.data!;
            print('Allowed Options: $allowedOptions');

            bool isAllowed(String key) => allowedOptions.contains(key);

            return Drawer(
              width: 65.w,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    height: 21.h,
                    child: DrawerHeader(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade300, Colors.blue.shade300],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Welcome!',
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          Text(
                            'Let’s get started!',
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.white70,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  ListTile(
                    leading: Icon(Icons.dashboard),
                    title: Text('Dashboard'),
                    onTap: () async {
                      final route = getDashboardRouteByRole(roleIdString);
                      Get.toNamed(route);
                    },
                  ),

                  /// Setup Section
                  if ([
                    'Permissions',
                    'Role',
                    'Location',
                    'Vendor',
                    'Fuel Type',
                    'Add User',
                    'Edit User',
                  ].any(isAllowed))
                    ExpansionTile(
                      leading: Icon(Icons.settings),
                      title: Text('Setup'),
                      children: [
                        if (isAllowed('User'))
                          ListTile(
                            leading: Icon(Icons.person_add),
                            title: Text('Create User'),
                            onTap: () => Get.toNamed(AppRoutes.adduser),
                          ),
                        if (isAllowed('Permissions'))
                          ListTile(
                            leading: Icon(Icons.lock),
                            title: Text('Permissions'),
                            onTap: () => Get.toNamed(AppRoutes.rolePermissions),
                          ),
                        if (isAllowed('Role'))
                          ListTile(
                            leading: Icon(Icons.admin_panel_settings),
                            title: Text('Role'),
                            onTap: () => Get.toNamed(AppRoutes.adminrole),
                          ),
                        if (isAllowed('Location'))
                          ListTile(
                            leading: Icon(Icons.location_on),
                            title: Text('Factory Location'),
                            onTap: () => Get.toNamed(AppRoutes.location),
                          ),
                        if (isAllowed('Vendor'))
                          ListTile(
                            leading: Icon(Icons.store),
                            title: Text('Define Vendor'),
                            onTap: () => Get.toNamed(AppRoutes.vendor),
                          ),
                        if (isAllowed('Fuel Type'))
                          ListTile(
                            leading: Icon(Icons.gas_meter),
                            title: Text('Define Fuel Type'),
                            onTap: () => Get.toNamed(AppRoutes.fueltype),
                          ),
                        // if (isAllowed('Assign Fuel Type'))
                        //   ListTile(
                        //     leading: Icon(Icons.assignment_add),
                        //     title: Text('Vendor Wise Fuel Type'),
                        //     onTap: () => Get.toNamed(AppRoutes.addassignments),
                        //   ),
                      ],
                    ),

                  /// Transactions
                  if (isAllowed('Supply Log') ||
                      isAllowed('Edit Supply Log') ||
                      isAllowed('Payment'))
                    ExpansionTile(
                      leading: Icon(Icons.swap_horiz),
                      title: Text('Transactions'),
                      children: [
                        if (isAllowed('Supply Log'))
                          ListTile(
                            leading: Icon(Icons.list_alt),
                            title: Text('Supply Log'),
                            onTap: () => Get.toNamed(AppRoutes.supplylog),
                          ),
                        if (isAllowed('Edit Supply Log'))
                          ListTile(
                            leading: Icon(Icons.edit),
                            title: Text(roleId == 17
                                ? 'Supply Log Approval'
                                : 'Edit Supply Log'),
                            onTap: roleId == 17
                                ? () => Get.toNamed(AppRoutes.supplylogsheet)
                                : () => Get.toNamed(AppRoutes.supplylogsheet),
                          ),
                        if (isAllowed('Payment'))
                          ListTile(
                            leading: Icon(Icons.payments),
                            title: Text('Payment'),
                            onTap: () => Get.toNamed(AppRoutes.payment),
                          ),
                      ],
                    ),

                  if (isAllowed('Supply log Invoice ') ||
                      isAllowed('Vendor Wise log') ||
                      isAllowed('Paymet Log') ||
                      (isAllowed('Ledger')))
                    ExpansionTile(
                      leading: Icon(Icons.report),
                      title: Text('Reports'),
                      children: [
                        if (isAllowed('Paymet Log'))
                          ListTile(
                            leading: Icon(Icons.payment),
                            title: Text('Paymet Log'),
                            onTap: () => Get.toNamed(AppRoutes.paymentlog),
                          ),
                        if (isAllowed('Vendor Wise log'))
                          ListTile(
                            leading: Icon(Icons.recent_actors),
                            title: Text('Vendor Wise log'),
                            onTap: () => Get.toNamed(AppRoutes.vendorwiselog),
                          ),
                        if (isAllowed('Ledger'))
                          ListTile(
                            leading: Icon(Icons.account_balance),
                            title: Text('Ledger'),
                            onTap: () => Get.toNamed(AppRoutes.ledger),
                          ),
                      ],
                    ),

                  ListTile(
                    leading: Icon(Icons.support_agent),
                    title: Text('Support'),
                    onTap: () {
                      Support().openWhatsAppGroup(context);
                    },
                  ),

                  ListTile(
                    leading: Icon(Icons.logout),
                    title: Text('Logout'),
                    onTap: () async {
                      final confirm = await Get.dialog<bool>(
                        AlertDialog(
                          title: Text('Logout'),
                          content: Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(
                              onPressed: () => Get.back(result: false),
                              child: Text('No'),
                            ),
                            TextButton(
                              onPressed: () => Get.back(result: true),
                              child: Text('YES'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await AuthService().logout(Get.context!);
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
