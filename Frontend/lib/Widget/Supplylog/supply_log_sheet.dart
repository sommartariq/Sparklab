import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mse/Widget/Supplylog/date_fields.dart';
import 'package:mse/Widget/Supplylog/image_picker.dart';
import 'package:mse/Widget/Supplylog/text_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/fueltypes.dart';
import '../../Api/location.dart';
import '../../Api/vendor.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class SupplyLogSheet extends StatefulWidget {
  final String screenTitle;

  final void Function({
    required String date,
    required String vehicleNumber,
    required String vehicleWeight,
    required String vendor,
    required String locationId,
    required String fueltypeId,
    required String rate,
    required File? vehicleImage,
    required File? weighSlipImage,
  }) onSave;

  final String? initialDate;
  final String? initialVehicleNumber;
  final String? initialVehicleWeight;
  final String? initialVendorId;
  final String? initialLocationId;
  final String? initialFueltypeId;
  final File? initialVehicleImage;
  final File? initialWeighSlipImage;
  final String? initialRate;

  SupplyLogSheet({
    super.key,
    required this.screenTitle,
    required this.onSave,
    this.initialDate,
    this.initialVehicleNumber,
    this.initialVehicleWeight,
    this.initialVendorId,
    this.initialLocationId,
    this.initialFueltypeId,
    this.initialRate,
    this.initialVehicleImage,
    this.initialWeighSlipImage,
  });

  @override
  State<SupplyLogSheet> createState() => _SupplyLogSheetState();
}

class _SupplyLogSheetState extends State<SupplyLogSheet> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _vehiclenoController = TextEditingController();
  final TextEditingController _vehicleweightController =
      TextEditingController();
  final TextEditingController _rateController = TextEditingController();

  File? _vehicleImage;
  File? _weighSlipImage;

  final VendorApiService _vendorApiService = VendorApiService();
  final LoactionApiService _locationApiService = LoactionApiService();
  final FueltypesApiService _fuelTypeApiService = FueltypesApiService();

  List<Map<String, dynamic>> _locations = [];
  String? _selectedLocationDescription;

  List<Map<String, dynamic>> _fuelTypes = [];
  int? _selectedFuelTypeId;
  bool _isLoadingFuelTypes = false;
  String? _fuelTypeError;
  String? _selectedLocationId;

  List<Map<String, dynamic>> _vendors = [];
  int? _selectedVendorId;
  bool _isLoadingVendors = false;
  String? _vendorError;

  @override
  void initState() {
    super.initState();

    // Pre-fill if editing
    _dateController.text = widget.initialDate ?? '';
    _vehiclenoController.text = widget.initialVehicleNumber ?? '';
    _vehicleweightController.text = widget.initialVehicleWeight ?? '';
    _rateController.text = widget.initialRate ?? '';

    // Fix: Better null handling for vendor ID
    if (widget.initialVendorId != null && widget.initialVendorId!.isNotEmpty) {
      _selectedVendorId = int.tryParse(widget.initialVendorId!);
    }

    if (widget.initialFueltypeId != null &&
        widget.initialFueltypeId!.isNotEmpty) {
      _selectedFuelTypeId = int.tryParse(widget.initialFueltypeId!);
    }

    // Fix: Handle initial location ID from widget
    if (widget.initialLocationId != null &&
        widget.initialLocationId!.isNotEmpty) {
      _selectedLocationId = widget.initialLocationId;
    }

    _vehicleImage = widget.initialVehicleImage;
    _weighSlipImage = widget.initialWeighSlipImage;

    _loadVendors();
    _loadUserLocation();
    _loadFuelTypes();
  }

  Future<void> _loadUserLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locationId = prefs.getString('locationId');
      print('Retrieved location_id: $locationId');

      final allLocations = await _locationApiService.fetchLocations();

      final matchedLocation = allLocations.firstWhere(
        (loc) => loc['id'].toString() == locationId,
        orElse: () => {},
      );

      setState(() {
        // Only set location if not already set from initial values
        if (_selectedLocationId == null || _selectedLocationId!.isEmpty) {
          _selectedLocationId = locationId;
        }
        _locations = allLocations;
        _selectedLocationDescription =
            matchedLocation['description'] ?? 'Unknown';
      });

      if (locationId == null || locationId.isEmpty) {
        print('Warning: No location_id found in SharedPreferences');
      }
    } catch (e) {
      print('Error loading user location: $e');
    }
  }

  Future<void> _loadFuelTypes() async {
    setState(() => _isLoadingFuelTypes = true);
    try {
      final fuelTypes = await _fuelTypeApiService.fetchFuelTypes();
      final activeFuelTypes = fuelTypes
          .where((f) => f['active'] == 'Y' || f['active'] == true)
          .toList();
      setState(() {
        _fuelTypes = activeFuelTypes;
        _isLoadingFuelTypes = false;
      });
    } catch (e) {
      setState(() {
        _fuelTypeError = 'Failed to load fuel types: ${e.toString()}';
        _isLoadingFuelTypes = false;
      });
    }
  }

  Future<void> _loadVendors() async {
    setState(() => _isLoadingVendors = true);
    try {
      final vendors = await _vendorApiService.fetchVendors();
      final activeVendors = vendors
          .where((v) =>
              v != null &&
              (v['active'] == 'Y' || v['active'] == true) &&
              v['id'] != null)
          .toList();

      setState(() {
        _vendors = activeVendors;
        _isLoadingVendors = false;
      });
    } catch (e) {
      setState(() {
        _vendorError = 'Failed to load vendors: ${e.toString()}';
        _isLoadingVendors = false;
      });
    }
  }

  Future<void> _handleImagePick(bool isVehicle) async {
    File? selectedImage = await ImagePickerHelper.pickImage(context);
    if (selectedImage != null) {
      setState(() {
        if (isVehicle) {
          _vehicleImage = selectedImage;
        } else {
          _weighSlipImage = selectedImage;
        }
      });
    }
  }

  void _handleSave() {
    String vendorId = _selectedVendorId?.toString() ?? '';
    String locationId = _selectedLocationId?.toString() ?? '';

    // Debug print to verify values
    print('Saving with:');
    print('Location ID: $locationId');
    print('Rate: ${_rateController.text}');
    print('Fuel Type ID: ${_selectedFuelTypeId?.toString() ?? ""}');

    widget.onSave(
      date: _dateController.text,
      vehicleNumber: _vehiclenoController.text,
      vehicleWeight: _vehicleweightController.text,
      vendor: vendorId,
      locationId: locationId,
      fueltypeId: _selectedFuelTypeId?.toString() ?? '',
      rate: _rateController.text,
      vehicleImage: _vehicleImage,
      weighSlipImage: _weighSlipImage,
    );
  }

  // Fix: Updated fuel type selection to properly handle rate display
  void _onFuelTypeChanged(int? val) {
    setState(() {
      _selectedFuelTypeId = val;

      if (val != null) {
        final selectedFuel = _fuelTypes.firstWhere(
          (f) => f['id'] == val || f['id'].toString() == val.toString(),
          orElse: () => {},
        );

        print('Selected fuel: $selectedFuel'); // Debug print

        if (selectedFuel.isNotEmpty && selectedFuel['rate'] != null) {
          final rateValue = selectedFuel['rate'].toString();
          _rateController.text = rateValue;
          print('Setting rate to: $rateValue'); // Debug print
        } else {
          _rateController.text = '';
          print('No rate found for selected fuel type'); // Debug print
        }
      } else {
        _rateController.text = '';
      }
    });
  }

  Widget _buildDropdown({
    required List<Map<String, dynamic>> items,
    required int? selectedId,
    required String label,
    required Function(int?) onChanged,
    required bool isLoading,
    String? error,
    required IconData icon,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Text(error, style: TextStyle(color: Colors.red, fontSize: 14.sp));
    }

    return Container(
      height: 6.5.h, // responsive height
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24.sp, color: Colors.grey),
          SizedBox(width: 3.w),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: selectedId,
                hint: Text(
                  label,
                  style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                ),
                isExpanded: true,
                iconSize: 24.sp,
                items: items.map((item) {
                  final id = item['id'];
                  final name = item['description'] ?? 'Unknown';
                  return DropdownMenuItem<int>(
                    value: id is int ? id : int.tryParse(id.toString()),
                    child: Text(name, style: TextStyle(fontSize: 16.sp)),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: widget.screenTitle,
      ),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Location Header (Fixed)
            Container(
              height: 6.h,
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(2.w),
              ),
              alignment: Alignment.center,
              child: Text(
                '$_selectedLocationDescription',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
            ),
            SizedBox(height: 2.h),

            // ✅ WhatsApp Help Button (Fixed)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => Support().openWhatsAppGroup(context),
                  borderRadius: BorderRadius.circular(2.w),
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
            SizedBox(height: 1.h),

            // 🔄 Scrollable Form Section
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Date",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    DateField(
                      icon: Icons.calendar_today,
                      size: 24,
                      labelText: 'Select Date',
                      controller: _dateController,
                    ),
                    SizedBox(height: 2.h),
                    Text("Vehicle Number",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    SimpleTextField(
                      icon: Icons.directions_car,
                      size: 24,
                      keyboardType: TextInputType.text,
                      labelText: 'Enter Vehicle Number',
                      obscureText: false,
                      controller: _vehiclenoController,
                      validator: (value) => null,
                    ),
                    SizedBox(height: 2.h),
                    Text("Vehicle Weight (KG)",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    SimpleTextField(
                      icon: Icons.directions_car_outlined,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Enter Vehicle Weight (KG)',
                      obscureText: false,
                      controller: _vehicleweightController,
                      validator: (value) => null,
                    ),
                    SizedBox(height: 2.h),
                    Text("Vendor",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    _buildDropdown(
                      items: _vendors,
                      selectedId: _selectedVendorId,
                      label: "Select Vendor",
                      onChanged: (val) =>
                          setState(() => _selectedVendorId = val),
                      isLoading: _isLoadingVendors,
                      error: _vendorError,
                      icon: Icons.person,
                    ),
                    SizedBox(height: 2.h),
                    Text("Fuel Type",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    _buildDropdown(
                      items: _fuelTypes,
                      selectedId: _selectedFuelTypeId,
                      label: "Select Fuel Type",
                      onChanged: _onFuelTypeChanged,
                      isLoading: _isLoadingFuelTypes,
                      error: _fuelTypeError,
                      icon: Icons.local_gas_station,
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildImageSelector("Vehicle Photo", _vehicleImage,
                            () => _handleImagePick(true)),
                        _buildImageSelector("Weight Slip", _weighSlipImage,
                            () => _handleImagePick(false)),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: const Color(0xFF5D5B8D),
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        "Save",
                        style: TextStyle(fontSize: 16.sp),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSelector(String label, File? image, VoidCallback onTap) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: image != null
                ? Colors.green.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            border: Border.all(
                color: image != null ? Colors.green : Colors.grey, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(image != null ? Icons.check_circle : Icons.image,
                size: 36),
          ),
        ),
      ],
    );
  }
}
