import '../Routes/routes.dart';

/// Helper to determine which dashboard to show based on roleId
String getDashboardRouteByRole(String roleId) {
  switch (roleId) {
    case '13':
      return '/dashboard';
    case '17':
      return '/dashboardceo';
    case '14':
      return '/dashboardmanager';
    case '30':
      return AppRoutes.dashboardfinance;
    default:
      return AppRoutes.dashboarduser;
  }
}
