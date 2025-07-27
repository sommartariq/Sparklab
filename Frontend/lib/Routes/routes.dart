import 'package:get/get.dart';
import 'package:mse_02/Payment/paymentlog.dart';
import 'package:mse_02/Views/Admin/AdminRole.dart';
import 'package:mse_02/Views/Admin/location.dart';
import 'package:mse_02/Views/Auth/Login.dart';
import 'package:mse_02/Views/Finance/dashboard.dart';
import 'package:mse_02/Views/Homepage/dashboard.dart';
import 'package:mse_02/Views/CEO/Dashboard.dart';
import 'package:mse_02/Views/Permission/Role.dart';
import 'package:mse_02/Views/Supplylog/supply_sheet.dart';
import 'package:mse_02/Views/User/viewUser.dart';
import 'package:mse_02/Widget/User/dashboard_user.dart';

import '../Views/Admin/vendor.dart';
import '../Views/FuelType/assignment.dart';
import '../Views/FuelType/fuel_type.dart';
import '../Views/Report/ledger.dart';
import '../Views/Report/paymentsheet.dart';
import '../Views/Report/supply_log_invoice.dart';
import '../Views/Report/vendor_wise_log.dart';
import '../Views/Supplylog/supply_log.dart';
import '../Views/Supplylog/view_supply_log.dart';
import '../Views/User/addUser.dart';

class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String dashboardCEO = '/dashboardceo';
  static const String dashboardManager = '/dashboardmanager';
  static const String adminrole = '/adminrole';
  static const String location = '/location';
  static const String vendor = '/vendor';
  static const String fueltype = '/fueltype';
  static const String adduser = '/adduser';
  static const String viewuser = '/viewuser';
  static const String supplylog = '/supplylog';
  static const String supplylogsheet = '/supplylogsheet';
  static const String supplysheet = '/supplysheet';
  static const String supplyloginvoice = '/supplyloginvoice';
  static const String vendorwiselog = '/vendorwiselog';
  static const String rolePermissions = '/rolePermissions';
  static const String paymentlog = '/paymentlog';
  static const String dashboarduser = '/dashboarduser';
  static const String dashboardfinance = '/dashboardfinance';
  static const String addassignments = '/addassignments';
  static const String ledger = '/ledger';
  static const String payment = '/payment';
}

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const Login(),
    ),
    GetPage(
      name: AppRoutes.dashboardfinance,
      page: () => const DashboardFinance(
        supplyLogs: [],
      ),
    ),
    GetPage(
      name: AppRoutes.dashboarduser,
      page: () => const DashboardUser(),
    ),
    GetPage(
      name: AppRoutes.rolePermissions,
      page: () => const RolePermissionScreen(),
    ),
    GetPage(
      name: AppRoutes.paymentlog,
      page: () => const PaymentLog(),
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const AddPayment(),
    ),
    GetPage(name: AppRoutes.addassignments, page: () => const Assignment()),
    GetPage(
      name: AppRoutes.adduser,
      page: () => const Adduser(),
    ),
    GetPage(
      name: AppRoutes.viewuser,
      page: () => const Viewuser(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const Dashboard(),
    ),
    GetPage(
      name: AppRoutes.dashboardCEO,
      page: () => const DashboardCEO(),
    ),
    GetPage(
      name: AppRoutes.dashboardManager,
      page: () => const Dashboard(),
    ),
    GetPage(
      name: AppRoutes.adminrole,
      page: () => const Adminrole(),
    ),
    GetPage(
      name: AppRoutes.location,
      page: () => const Location(),
    ),
    GetPage(
      name: AppRoutes.vendor,
      page: () => const Vendor(),
    ),
    GetPage(
      name: AppRoutes.fueltype,
      page: () => const FuelTypes(),
    ),
    GetPage(
      name: AppRoutes.supplylog,
      page: () => const AddSupplyLog(),
    ),
    GetPage(
      name: AppRoutes.supplylogsheet,
      page: () => const ViewSupplyLog(),
    ),
    GetPage(
      name: AppRoutes.supplysheet,
      page: () => const SupplySheets(),
    ),
    GetPage(
      name: AppRoutes.supplyloginvoice,
      page: () => const SupplyLogInvoice(),
    ),
    GetPage(
      name: AppRoutes.vendorwiselog,
      page: () => const VendorWiseLog(),
    ),
    GetPage(
      name: AppRoutes.ledger,
      page: () => const Ledger(),
    ),
  ];
}
