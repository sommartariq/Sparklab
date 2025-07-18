import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mse_02/Routes/routes.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Widget/DashboardRoutes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.containsKey('authToken');
  final roleId = prefs.getString('roleId') ?? '';

  runApp(
    MyApp(
      initialRoute:
          isLoggedIn ? getDashboardRouteByRole(roleId) : AppRoutes.home,
    ),
  );
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: GetMaterialApp(
            title: 'MashaAllah Steam Energy',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              useMaterial3: true,
            ),
            initialRoute: initialRoute,
            getPages: AppPages.routes,
          ),
        );
      },
    );
  }
}
