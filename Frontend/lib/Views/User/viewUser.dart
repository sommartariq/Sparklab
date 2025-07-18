import 'package:flutter/material.dart';
import 'package:mse_02/Views/User/addUser.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/register.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class Viewuser extends StatefulWidget {
  const Viewuser({super.key});

  @override
  State<Viewuser> createState() => _ViewuserState();
}

class _ViewuserState extends State<Viewuser> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<dynamic> users = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => isLoading = true);
    final result = await AuthRegisterService().getUsers();
    setState(() {
      users = result ?? [];
      isLoading = false;
    });
  }

  Future<void> deleteUser(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await AuthRegisterService().deleteUser(id);
      if (result['success']) {
        showTopMessage(context, "User deleted successfully");
        fetchUsers();
      } else {
        showTopMessage(context, "Failed to delete user", isError: true);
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
        title: "View User",
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => Support().openWhatsAppGroup(context),
                  borderRadius: BorderRadius.circular(8),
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
            SizedBox(height: 2.h),
            isLoading
                ? Center(child: CircularProgressIndicator())
                : users.isEmpty
                    ? Center(child: Text("No users found"))
                    : Expanded(
                        child: ListView.builder(
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            final roleDescription =
                                user['role_description'] ?? "N/A";
                            final locationDescription =
                                user['location_description'] ?? "N/A";

                            return Card(
                              margin: EdgeInsets.symmetric(vertical: 1.h),
                              child: ListTile(
                                title: Text(user['username'] ?? ''),
                                subtitle: Text(
                                  'Email: ${user['email'] ?? 'N/A'}\nRole: $roleDescription\nLocation: $locationDescription',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.edit),
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                Adduser(user: user),
                                          ),
                                        );
                                        if (result == true) {
                                          fetchUsers(); // refresh after edit
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.delete),
                                      onPressed: () => deleteUser(user['id']),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ],
        ),
      ),
    );
  }
}
