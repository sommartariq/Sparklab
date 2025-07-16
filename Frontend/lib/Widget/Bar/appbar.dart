import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  final String title;

  const MyAppBar({
    Key? key,
    required this.scaffoldKey,
    this.title = "Dashboard",
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(28.h);

  Future<void> _handleLogout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    bool remember = prefs.getBool('remember_me') ?? false;

    await prefs.remove('authToken');
    await prefs.remove('roleId');
    await prefs.remove('locationId');
    await prefs.remove('role');

    if (!remember) {
      await prefs.remove('email');
      await prefs.remove('password');
      await prefs.remove('remember_me');
    }

    Navigator.of(context).pop();
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 28.h,
      child: Column(
        children: [
          Container(
            height: 20.h,
            width: double.infinity,
            color: Colors.blue.shade100,
            alignment: Alignment.center,
            child: Image.asset(
              'assets/logo/mills.png',
              height: 10.h,
            ),
          ),
          Container(
            height: 8.h,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black),
                  onPressed: () {
                    scaffoldKey.currentState?.openDrawer();
                  },
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'latoRegular',
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.person, color: Colors.black),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final email = prefs.getString('email') ?? 'Not available';
                    final role = prefs.getString('role') ?? 'User';

                    showModalBottomSheet(
                      context: context,
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) {
                        return Padding(
                          padding: EdgeInsets.all(4.w),
                          child: SizedBox(
                            width: 90.w,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.person,
                                    size: 8.h, color: Colors.blue),
                                SizedBox(height: 2.h),
                                Text(
                                  email,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  'Role: $role',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                ElevatedButton.icon(
                                  onPressed: () => _handleLogout(context),
                                  icon: const Icon(Icons.logout),
                                  label: Text(
                                    'Logout',
                                    style: TextStyle(fontSize: 16.sp),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                        vertical: 1.5.h, horizontal: 6.w),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(3.w),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
