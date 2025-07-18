import 'package:flutter/material.dart';
import 'package:mse_02/Views/FuelType/fuel_type.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../Api/fueltypes.dart';
import '../../Api/WhatsAppSupport.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Bar/appbar.dart';
import '../../Widget/Drawer/custom_drawer.dart';

class FuelTypesListScreen extends StatefulWidget {
  const FuelTypesListScreen({super.key});

  @override
  State<FuelTypesListScreen> createState() => _FuelTypesListScreenState();
}

class _FuelTypesListScreenState extends State<FuelTypesListScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FueltypesApiService _apiService = FueltypesApiService();

  List<Map<String, dynamic>> _fuelTypes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFuelTypes();
  }

  Future<void> _loadFuelTypes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fuelTypes = await _apiService.fetchFuelTypes();
      setState(() {
        _fuelTypes = fuelTypes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        showTopMessage(context, 'Failed to load fuel type', isError: true);
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteFuelType(String id, String description) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete "$description"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child:
                  const Text("Delete", style: TextStyle(color: Colors.white)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
        );

        await _apiService.deleteFuelTypes(id);

        // Close loading indicator
        Navigator.of(context).pop();

        showTopMessage(context, '$description deleted successfully');

        // Reload the list
        _loadFuelTypes();
      } catch (e) {
        // Close loading indicator
        Navigator.of(context).pop();

        showTopMessage(context, 'Error deleting fuel type: ${e.toString()}',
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
        title: "Fuel Types List",
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          children: [
            // Help button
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

            // Header with refresh button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Fuel Types',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // Content area
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 8.h,
              color: Colors.red,
            ),
            SizedBox(height: 2.h),
            Text(
              'Error loading fuel types',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 2.h),
            ElevatedButton(
              onPressed: _loadFuelTypes,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_fuelTypes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_gas_station_outlined,
              size: 8.h,
              color: Colors.grey,
            ),
            SizedBox(height: 2.h),
            Text(
              'No fuel types found',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Create your first fuel type to get started',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _fuelTypes.length,
      itemBuilder: (context, index) {
        final fuelType = _fuelTypes[index];
        final isActive = fuelType['active']?.toString().toUpperCase() == 'Y';

        return Card(
          margin: EdgeInsets.only(bottom: 2.h),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        fuelType['description'] ?? 'No Description',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rate',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '\Rs${fuelType['rate'] ?? '0.00'}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF5D5B8D),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () async {
                            // Navigate to edit screen
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => FuelTypes(
                                  fuelTypeData: fuelType,
                                  isEditMode: true,
                                ),
                              ),
                            );

                            // If the edit was successful, refresh the list
                            if (result == true) {
                              _loadFuelTypes();
                            }
                          },
                          icon: const Icon(Icons.edit),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          onPressed: () => _deleteFuelType(
                            fuelType['id']?.toString() ?? '',
                            fuelType['description'] ?? 'Unknown',
                          ),
                          icon: const Icon(Icons.delete),
                          tooltip: 'Delete',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
