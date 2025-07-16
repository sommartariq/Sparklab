import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/role.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class RolePermissionScreen extends StatefulWidget {
  const RolePermissionScreen({super.key});

  @override
  State<RolePermissionScreen> createState() => _RolePermissionScreenState();
}

class _RolePermissionScreenState extends State<RolePermissionScreen> {
  late Future<List<Map<String, dynamic>>> _rolesFuture;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Map<String, Map<String, bool>> rolePermissions = {};

  final List<String> drawerOptions = [
    'Permissions',
    'Role',
    'Location',
    'Vendor',
    'Fuel Type',
    'Assign Fuel Type',
    'User',
    'Supply Log',
    'Edit Supply Log',
    'Paymet Log',
    'Reports',
    'Supply log Invoice',
    'Vendor Wise log',
    'Ledger',
  ];

  final Map<String, String> optionLabels = {
    'Permissions': 'Permissions',
    'Role': 'Role',
    'Location': 'Location',
    'Vendor': 'Vendor',
    'Fuel Type': 'Fuel Type',
    'Assign Fuel Type': 'Assign Fuel Type',
    'User': 'User',
    'Supply Log': 'Supply Log',
    'Edit Supply Log': 'Edit Supply Log',
    'Paymet Log': 'Paymet Log',
    'Reports': 'Reports',
    'Supply log Invoice': 'Supply log Invoice',
    'Vendor Wise log': 'Vendor Wise log',
    'Ledger': 'Ledger',
  };

  @override
  void initState() {
    super.initState();
    _rolesFuture = _loadRolesWithPermissions();
  }

  Future<List<Map<String, dynamic>>> _loadRolesWithPermissions() async {
    try {
      final roles = await RoleApiService().fetchRoles();

      print('🔍 DEBUG: Received ${roles.length} roles from API');

      for (var role in roles) {
        final roleId = role['id'].toString();

        // Initialize all permissions to false first
        rolePermissions[roleId] = {
          for (var option in drawerOptions) option: false,
        };

        // Load permissions from backend
        if (role['permissions'] != null) {
          if (role['permissions'] is Map) {
            final backendPermissions =
                Map<String, dynamic>.from(role['permissions']);

            // print('🔍 DEBUG: Backend permissions map: $backendPermissions');

            // Update permissions based on backend data
            backendPermissions.forEach((key, value) {
              // print(
              //     '🔍 DEBUG: Checking key: "$key" with value: $value (${value.runtimeType})');

              // Use exact key matching since backend stores exact keys
              if (rolePermissions[roleId]!.containsKey(key)) {
                rolePermissions[roleId]![key] = value == true;
                // print('✅ DEBUG: Set $key = ${value == true} for role $roleId');
              } else {
                // print('❌ DEBUG: Key "$key" not found in drawerOptions');
                // print(
                //     '❌ DEBUG: Available keys: ${rolePermissions[roleId]!.keys.toList()}');
              }
            });
          } else {
            // print(
            //     '❌ DEBUG: Permissions is not a Map, it\'s: ${role['permissions'].runtimeType}');
          }
        } else {
          // print('❌ DEBUG: No permissions found for role $roleId');
        }

        // print(
        //     '🔍 DEBUG: Final permissions for role $roleId: ${rolePermissions[roleId]}');
        // print('---');
      }

      return roles;
    } catch (error) {
      // print('❌ ERROR loading roles: $error');
      rethrow;
    }
  }

  Future<void> _updatePermission(
      String roleId, String permissionKey, bool value) async {
    try {
      // Update locally first
      setState(() {
        rolePermissions[roleId]?[permissionKey] = value;
      });

      // Send to backend
      await RoleApiService()
          .updatePermissions(roleId, rolePermissions[roleId]!);

      if (mounted) {
        showTopMessage(context, 'Permission updated successfully');
      }
    } catch (error) {
      // Revert local change on error
      setState(() {
        rolePermissions[roleId]?[permissionKey] = !value;
      });

      if (mounted) {
        showTopMessage(context, 'Error updating permission: $error',
            isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: "Role Permission",
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _rolesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 6.h, color: Colors.red),
                  SizedBox(height: 2.h),
                  Text('Error: ${snapshot.error}'),
                  SizedBox(height: 2.h),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _rolesFuture = _loadRolesWithPermissions();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final roles = snapshot.data!;

          if (roles.isEmpty) {
            return const Center(
              child: Text('No roles found'),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(2.w),
            itemCount: roles.length,
            itemBuilder: (context, index) {
              final role = roles[index];
              final roleId = role['id'].toString();
              final roleName = role['description'] ?? 'Unknown Role';

              return Card(
                margin: EdgeInsets.only(bottom: 2.h),
                child: ExpansionTile(
                  title: Text(
                    roleName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: drawerOptions.map((optionKey) {
                    final isEnabled =
                        rolePermissions[roleId]?[optionKey] ?? false;
                    final label = optionLabels[optionKey] ?? optionKey;

                    return Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: SwitchListTile(
                        key: ValueKey('$roleId-$optionKey'),
                        title: Text(
                          label,
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        value: isEnabled,
                        activeTrackColor: Colors.green,
                        onChanged: (value) {
                          _updatePermission(roleId, optionKey, value);
                        },
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
