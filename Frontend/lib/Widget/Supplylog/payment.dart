import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Widget/Supplylog/date_fields.dart';
import 'package:mse_02/Widget/Supplylog/image_picker.dart';
import 'package:mse_02/Widget/Supplylog/text_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/location.dart';
import '../../Api/vendor.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class PaymentSheet extends StatefulWidget {
  final String screenTitle;
  final String initialchequeno;
  final String initialVendorId;
  final String initialchequeamount;
  final File? initialChequeImage;
  final File? initialChequePdf;

  final void Function({
    required String date,
    required String chequeno,
    required String vendor,
    required String chequeamount,
    required File? chequeImage,
    required File? chequePdf,
  }) onSave;

  final String? initialDate;

  PaymentSheet({
    Key? key,
    required this.screenTitle,
    required this.onSave,
    required this.initialDate,
    required this.initialchequeno,
    required this.initialVendorId,
    required this.initialchequeamount,
    required this.initialChequeImage,
    required this.initialChequePdf,
  }) : super(key: key);

  @override
  State<PaymentSheet> createState() => PaymentSheetState();
}

class PaymentSheetState extends State<PaymentSheet> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _chequenoController = TextEditingController();
  final TextEditingController _chequeAmountController = TextEditingController();

  File? _chequeImage;
  File? _chequePdf;

  final VendorApiService _vendorApiService = VendorApiService();
  final LoactionApiService _locationApiService = LoactionApiService();

  List<Map<String, dynamic>> _locations = [];
  String? _selectedLocationDescription;

  List<Map<String, dynamic>> _vendors = [];
  int? _selectedVendorId;
  bool _isLoadingVendors = false;
  String? _vendorError;
  String? _selectedLocationId;

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,##,##0.00', 'en_IN');
    return formatter.format(number);
  }

  void resetForm() {
    setState(() {
      _dateController.clear();
      _chequenoController.clear();
      _chequeAmountController.clear();
      _selectedVendorId = null;
      _chequeImage = null;
      _chequePdf = null;
    });
  }

  @override
  void initState() {
    super.initState();

    _dateController.text = widget.initialDate ?? '';
    _chequenoController.text = widget.initialchequeno ?? '';
    _chequeAmountController.text = widget.initialchequeamount ?? '';

    if (widget.initialVendorId != null && widget.initialVendorId!.isNotEmpty) {
      _selectedVendorId = int.tryParse(widget.initialVendorId!);
    }

    _chequeImage = widget.initialChequeImage;
    _chequePdf = widget.initialChequePdf;

    _loadVendors();
    _loadUserLocation();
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

  @override
  void dispose() {
    _dateController.dispose();
    _chequenoController.dispose();
    _chequeAmountController.dispose();
    super.dispose();
  }

  Future<void> _handleImagePick(bool isVehicle) async {
    File? selectedImage = await ImagePickerHelper.pickImage(context);
    if (selectedImage != null) {
      setState(() {
        if (isVehicle) {
          _chequeImage = selectedImage;
        }
      });
    }
  }

  // New: Handle PDF picking
  Future<void> _handlePdfPick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _chequePdf = File(result.files.single.path!);
      });
    }
  }

  void _handleSave() {
    String vendorId = _selectedVendorId?.toString() ?? '';

    widget.onSave(
      date: _dateController.text,
      chequeno: _chequenoController.text,
      vendor: vendorId,
      chequeamount: _chequeAmountController.text,
      chequeImage: _chequeImage,
      chequePdf: _chequePdf,
    );
  }

  Widget _buildDropdown({
    required List<Map<String, dynamic>> items,
    required int? selectedId,
    required String label,
    required Function(int?) onChanged,
    required bool isLoading,
    String? error,
    required IconData icon,
    required bool enabled,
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
                onChanged: enabled ? onChanged : null,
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
            // Location Header (Fixed)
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

            // WhatsApp Help Button (Fixed)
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

            // Scrollable Form Section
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
                    Text("Cheque Number",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    SimpleTextField(
                      icon: Icons.pages,
                      size: 24,
                      keyboardType: TextInputType.text,
                      labelText: 'Enter cheque Number',
                      obscureText: false,
                      controller: _chequenoController,
                      validator: (value) => null,
                      enabled: true,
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
                      enabled: true,
                    ),
                    SizedBox(height: 2.h),
                    Text("Cheque Amount",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.sp)),
                    SimpleTextField(
                      icon: Icons.attach_money,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Cheque Amount',
                      obscureText: false,
                      controller: _chequeAmountController,
                      validator: (value) => null,
                      enabled: true,
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildImageSelector("Cheque Photo", _chequeImage,
                            () => _handleImagePick(true)),
                        _buildPdfSelector(
                            "Cheque PDF", _chequePdf, _handlePdfPick),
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

  // ✅ New: Build PDF picker widget
  Widget _buildPdfSelector(String label, File? pdfFile, VoidCallback onTap) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: pdfFile != null
                ? Colors.green.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
            border: Border.all(
                color: pdfFile != null ? Colors.green : Colors.grey, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(
                pdfFile != null ? Icons.check_circle : Icons.picture_as_pdf,
                size: 36),
          ),
        ),
      ],
    );
  }
}
