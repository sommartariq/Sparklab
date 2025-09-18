import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mse_02/Helper/formatCommaSeparated.dart';
import 'package:mse_02/Widget/Supplylog/date_fields.dart';
import 'package:mse_02/Widget/Supplylog/image_picker.dart';
import 'package:mse_02/Widget/Supplylog/text_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/WhatsAppSupport.dart';
import '../../Api/fueltypes.dart';
import '../../Api/location.dart';
import '../../Api/vendor.dart';
import '../../Api/assignment.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';

class SupplyLogSheet extends StatefulWidget {
  final String screenTitle;

  final void Function({
    required String date,
    required String invoicenumber,
    required String quantity,
    required String vendor,
    required String locationId,
    required String fueltypeId,
    required String rate,
    required String value,
    required String gst,
    required String gstAmount,
    required String totalValue,
    required File? vehicleImage,
    required File? invoicepdf,
  })
  onSave;

  final String? initialDate;
  final String? initialinvoicenumber;
  final String? initialquantity;
  final String? initialVendorId;
  final String? initialLocationId;
  final String? initialFueltypeId;
  final String? initialValue;
  final String? initialGst;
  final String? initialGstAmount;
  final String? initialTotalValue;
  final File? initialVehicleImage;
  final File? initialInvoicePdf;
  final String? initialRate;

  SupplyLogSheet({
    Key? key,
    required this.screenTitle,
    required this.onSave,
    this.initialDate,
    this.initialinvoicenumber,
    this.initialquantity,
    this.initialVendorId,
    this.initialLocationId,
    this.initialFueltypeId,
    this.initialRate,
    this.initialVehicleImage,
    this.initialInvoicePdf,
    this.initialValue,
    this.initialGst,
    this.initialGstAmount,
    this.initialTotalValue,
  }) : super(key: key);

  @override
  State<SupplyLogSheet> createState() => SupplyLogSheetState();
}

class SupplyLogSheetState extends State<SupplyLogSheet> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _invoicenoController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _gstController = TextEditingController();
  final TextEditingController _totalValueController = TextEditingController();
  final TextEditingController _gstAmountController = TextEditingController();

  File? _vehicleImage;
  File? _invoicePdf;

  final VendorApiService _vendorApiService = VendorApiService();
  final LoactionApiService _locationApiService = LoactionApiService();
  final FueltypesApiService _fuelTypeApiService = FueltypesApiService();
  final AssignmentApi _assignmentApiService = AssignmentApi();

  List<Map<String, dynamic>> _locations = [];
  String? _selectedLocationDescription;

  List<Map<String, dynamic>> _assignedFuelTypes = [];
  bool _isLoadingAssignedFuelTypes = false;
  String? _assignedFuelTypeError;

  List<Map<String, dynamic>> _fuelTypes = [];
  int? _selectedFuelTypeId;
  bool _isLoadingFuelTypes = false;
  String? _fuelTypeError;
  String? _selectedLocationId;

  List<Map<String, dynamic>> _vendors = [];
  int? _selectedVendorId;
  bool _isLoadingVendors = false;
  String? _vendorError;

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return formatter.format(number);
  }

  void resetForm() {
    _dateController.clear();
    _invoicenoController.clear();
    _quantityController.clear();
    _rateController.clear();
    _valueController.clear();
    _gstController.clear();
    _gstAmountController.clear();
    _totalValueController.clear();
    _vehicleImage = null;
    _invoicePdf = null;
  }

  void _updateValue() {
    final quantity = double.tryParse(_quantityController.text.replaceAll(',', '')) ?? 0;
    final rate = double.tryParse(_rateController.text.replaceAll(',', '')) ?? 0;
    final gstRate = double.tryParse(_gstController.text.replaceAll(',', '')) ?? 0;

    if (quantity > 0 && rate > 0) {
      final newBase = quantity * rate;
      final newGst = (newBase * gstRate) / 100;
      final newTotal = newBase + newGst;

      _valueController.text = _formatNumber(newBase);
      _gstAmountController.text = _formatNumber(newGst);
      _totalValueController.text = _formatNumber(newTotal);
    }
  }

  @override
  void initState() {
    super.initState();

    _dateController.text = widget.initialDate ?? '';

    _invoicenoController.text = widget.initialinvoicenumber ?? '';
    commaFormatter(_invoicenoController, initial: widget.initialinvoicenumber);

    _quantityController.text = widget.initialquantity ?? '';
    commaFormatter(_quantityController, initial: widget.initialquantity);

    // _rateController.text = widget.initialRate ?? '';
    _rateController.text = widget.initialRate != null && widget.initialRate!.isNotEmpty
        ? (double.tryParse(widget.initialRate!)?.toStringAsFixed(1) ?? '')
        : '';

    // _valueController.text = widget.initialValue ?? '';
    _valueController.text = widget.initialValue != null && widget.initialValue!.isNotEmpty
        ? _formatNumber(double.tryParse(widget.initialValue!) ?? 0)
        : '';

    _gstController.text =
        (widget.initialGst != null && widget.initialGst!.isNotEmpty && double.tryParse(widget.initialGst!) != null)
        ? widget.initialGst!
        : '18'; // Default to 18% if initialGst is invalid

    _valueController.text = widget.initialGstAmount != null && widget.initialGstAmount!.isNotEmpty
        ? (double.tryParse(widget.initialGstAmount!)?.toStringAsFixed(1) ?? '')
        : '';

    _totalValueController.text = widget.initialTotalValue ?? '';

    _quantityController.addListener(_updateValue);
    _rateController.addListener(_updateValue);

    if (widget.initialVendorId != null && widget.initialVendorId!.isNotEmpty) {
      _selectedVendorId = int.tryParse(widget.initialVendorId!);
    }

    if (widget.initialFueltypeId != null && widget.initialFueltypeId!.isNotEmpty) {
      _selectedFuelTypeId = int.tryParse(widget.initialFueltypeId!);
    }

    if (widget.initialLocationId != null && widget.initialLocationId!.isNotEmpty) {
      _selectedLocationId = widget.initialLocationId;
    }

    _vehicleImage = widget.initialVehicleImage;
    _invoicePdf = widget.initialInvoicePdf;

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

      final matchedLocation = allLocations.firstWhere((loc) => loc['id'].toString() == locationId, orElse: () => {});

      setState(() {
        // Only set location if not already set from initial values
        if (_selectedLocationId == null || _selectedLocationId!.isEmpty) {
          _selectedLocationId = locationId;
        }
        _locations = allLocations;
        _selectedLocationDescription = matchedLocation['description'] ?? 'Unknown';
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
      final activeFuelTypes = fuelTypes.where((f) => f['active'] == 'Y' || f['active'] == true).toList();

      setState(() {
        _fuelTypes = activeFuelTypes;
        _isLoadingFuelTypes = false;

        // 👉 Auto-select LPG if no fuel type is pre-selected
        if (_selectedFuelTypeId == null) {
          final lpgFuel = _fuelTypes.firstWhere(
            (f) => f['description'].toString().toLowerCase().contains('lpg'),
            orElse: () => {},
          );

          if (lpgFuel.isNotEmpty) {
            _selectedFuelTypeId = lpgFuel['id'] is int ? lpgFuel['id'] : int.tryParse(lpgFuel['id'].toString());
            _onFuelTypeChanged(_selectedFuelTypeId);
          }
        }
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
          .where((v) => v != null && (v['active'] == 'Y' || v['active'] == true) && v['id'] != null)
          .toList();

      setState(() {
        _vendors = activeVendors;
        _isLoadingVendors = false;
      });

      // If a vendor is pre-selected, load assigned fuel types
      if (_selectedVendorId != null) {
        print('Loading assigned fuel types for vendor: $_selectedVendorId');
        _loadAssignedFuelTypes(_selectedVendorId.toString());
      }
    } catch (e) {
      setState(() {
        _vendorError = 'Failed to load vendors: ${e.toString()}';
        _isLoadingVendors = false;
      });
    }
  }

  Future<void> _loadAssignedFuelTypes(String vendorId) async {
    setState(() {
      _isLoadingAssignedFuelTypes = true;
      _assignedFuelTypeError = null;
    });

    try {
      final assignedFuelTypes = await _assignmentApiService.fetchAssignedFuelTypes(vendorId);
      print('Assigned Fuel Types for Vendor $vendorId: $assignedFuelTypes');
      setState(() {
        _assignedFuelTypes = assignedFuelTypes;
        _isLoadingAssignedFuelTypes = false;

        // Filter fuel types to only include assigned ones
        _fuelTypes = _fuelTypes.where((fuelType) {
          return _assignedFuelTypes.any(
            (assigned) =>
                assigned['fueltype_id'] == fuelType['id'] ||
                assigned['fueltype_id'].toString() == fuelType['id'].toString(),
          );
        }).toList();
        print('Filtered Fuel Types: $_fuelTypes');

        // Reset selected fuel type if it’s no longer valid
        if (_selectedFuelTypeId != null &&
            !_fuelTypes.any(
              (f) => f['id'] == _selectedFuelTypeId || f['id'].toString() == _selectedFuelTypeId.toString(),
            )) {
          _selectedFuelTypeId = null;
        }

        // Auto-select a fuel type (prefer LPG, otherwise first available)
        if (_fuelTypes.isNotEmpty && _selectedFuelTypeId == null) {
          final lpgFuel = _fuelTypes.firstWhere(
            (f) => f['description'].toString().toLowerCase().contains('lpg'),
            orElse: () => _fuelTypes[0],
          );

          _selectedFuelTypeId = lpgFuel['id'] is int ? lpgFuel['id'] : int.tryParse(lpgFuel['id'].toString());
          print('Auto-selected fuel type: $_selectedFuelTypeId');
          _onFuelTypeChanged(_selectedFuelTypeId); // Trigger rate and GST update
        } else if (_fuelTypes.isEmpty) {
          _selectedFuelTypeId = null;
          _rateController.text = '';
          _gstController.text = '18';
          print('No fuel types assigned, GST set to: ${_gstController.text}');
        }
      });
    } catch (e) {
      setState(() {
        _assignedFuelTypeError = 'Failed to load assigned fuel types: ${e.toString()}';
        _isLoadingAssignedFuelTypes = false;
        _fuelTypes = [];
        _selectedFuelTypeId = null;
        _rateController.text = '';
        _gstController.text = '18';
        print('Error loading fuel types, GST set to: ${_gstController.text}');
      });
    }
  }

  void _onFuelTypeChanged(int? val) {
    setState(() {
      _selectedFuelTypeId = val;
      print('Fuel type changed to: $val');

      if (val != null) {
        final selectedAssignment = _assignedFuelTypes.firstWhere(
          (a) => a['fueltype_id'] == val || a['fueltype_id'].toString() == val.toString(),
          orElse: () => {},
        );
        print('Selected Assignment: $selectedAssignment');

        if (selectedAssignment.isNotEmpty) {
          final rateValue = selectedAssignment['rate']?.toString() ?? '';
          // Use assignment GST if valid, otherwise default to 18%
          final gstValue =
              (selectedAssignment['gst'] != null &&
                  selectedAssignment['gst'].toString().isNotEmpty &&
                  double.tryParse(selectedAssignment['gst'].toString()) != null)
              ? selectedAssignment['gst'].toString()
              : '18';
          // _rateController.text = rateValue;
          final rawRate = selectedAssignment['rate']?.toString() ?? '';
          final parsedRate = double.tryParse(rawRate);
          _rateController.text = parsedRate != null ? _formatNumber(parsedRate) : '';

          _gstController.text = gstValue;

          print('GST set to: $gstValue, Rate set to: $rateValue');
          _updateValue();
        } else {
          _rateController.text = '';
          _gstController.text = '18';
          print('No assignment found, GST set to: ${_gstController.text}');
        }
      } else {
        _rateController.text = '';
        _gstController.text = '18';
        print('No fuel type selected, GST set to: ${_gstController.text}');
      }
    });
  }

  @override
  void dispose() {
    _quantityController.removeListener(_updateValue);
    _rateController.removeListener(_updateValue);
    _gstAmountController.dispose();

    _dateController.dispose();
    _gstController.dispose();
    _totalValueController.dispose();
    _invoicenoController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _handleImagePick(bool isVehicle) async {
    File? selectedImage = await ImagePickerHelper.pickImage(context);
    if (selectedImage != null) {
      setState(() {
        if (isVehicle) {
          _vehicleImage = selectedImage;
        }
      });
    }
  }

  // New: Handle PDF picking
  Future<void> _handlePdfPick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);

    if (result != null && result.files.single.path != null) {
      setState(() {
        _invoicePdf = File(result.files.single.path!);
      });
    }
  }

  void _handleSave() {
    String vendorId = _selectedVendorId?.toString() ?? '';
    String locationId = _selectedLocationId?.toString() ?? '';

    // Parse formatted values back to raw decimal strings
    String rawValue = _valueController.text.replaceAll(',', '');
    String rawGstAmount = _gstAmountController.text.replaceAll(',', '');
    String rawTotalValue = _totalValueController.text.replaceAll(',', '');

    print('Saving with GST: ${_gstController.text}');

    widget.onSave(
      date: _dateController.text,
      invoicenumber: _invoicenoController.text,
      quantity: _quantityController.text,
      vendor: vendorId,
      locationId: locationId,
      fueltypeId: _selectedFuelTypeId?.toString() ?? '',
      rate: _rateController.text,
      value: rawValue,
      gst: _gstController.text,
      gstAmount: rawGstAmount,
      totalValue: rawTotalValue,
      vehicleImage: _vehicleImage,
      invoicepdf: _invoicePdf,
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
      return Text(
        error,
        style: TextStyle(color: Colors.red, fontSize: 14.sp),
      );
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
                onChanged: (val) {
                  print('Dropdown changed: $label, value: $val');
                  onChanged(val);
                  if (label == "Select Vendor" && val != null) {
                    _loadAssignedFuelTypes(val.toString());
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('Building UI, GST value: ${_gstController.text}');
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(scaffoldKey: _scaffoldKey, title: widget.screenTitle),
      body: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 6.h,
              decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(2.w)),
              alignment: Alignment.center,
              child: Text(
                _selectedLocationDescription ?? 'Unknown',
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.red),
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
                      Image.asset('assets/logo/whatsapp-logo.png', height: 4.h),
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
                    Text(
                      "Date",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    DateField(
                      icon: Icons.calendar_today,
                      size: 24,
                      labelText: 'Select Date',
                      controller: _dateController,
                      onDateChanged: _updateValue,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Invoice Number",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.receipt_long,
                      size: 24,
                      keyboardType: TextInputType.text,
                      labelText: 'Enter Invoice Number',
                      obscureText: false,
                      controller: _invoicenoController,
                      validator: (value) => null,
                      enabled: true,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Quantity",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.numbers,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Enter Quantity',
                      obscureText: false,
                      controller: _quantityController,
                      validator: (value) => null,
                      enabled: true,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Vendor",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    _buildDropdown(
                      items: _vendors,
                      selectedId: _selectedVendorId,
                      label: "Select Vendor",
                      onChanged: (val) {
                        print('Vendor selected: $val');
                        setState(() => _selectedVendorId = val);
                        if (val != null) {
                          _loadAssignedFuelTypes(val.toString());
                        } else {
                          // Clear fuel type and rate if no vendor is selected
                          setState(() {
                            _fuelTypes = [];
                            _selectedFuelTypeId = null;
                            _rateController.text = '';
                            _gstController.text = '18';
                          });
                        }
                      },
                      isLoading: _isLoadingVendors,
                      error: _vendorError,
                      icon: Icons.person,
                      enabled: true,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Fuel Type",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    _buildDropdown(
                      items: _fuelTypes,
                      selectedId: _selectedFuelTypeId,
                      label: "Select Fuel Type",
                      onChanged: _onFuelTypeChanged, // Set to null to prevent user interaction
                      isLoading: _isLoadingAssignedFuelTypes,
                      error: _assignedFuelTypeError,
                      icon: Icons.local_gas_station,
                      enabled: false, // Explicitly disable the dropdown
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Rate",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.attach_money,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Rate',
                      obscureText: false,
                      controller: _rateController,
                      validator: (value) => null,
                      enabled: false,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Value (Excl. GST)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.calculate,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Value (Excl. GST)',
                      obscureText: false,
                      controller: _valueController,
                      validator: (value) => null,
                      enabled: false,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "GST (%)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.percent,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'GST (%)',
                      obscureText: false,
                      controller: _gstController,
                      validator: (value) => null,
                      enabled: false,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "GST Amount",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.receipt,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'GST Amount',
                      obscureText: false,
                      controller: _gstAmountController,
                      validator: (value) => null,
                      enabled: false,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "Total Value (Incl. GST)",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
                    ),
                    SimpleTextField(
                      icon: Icons.money,
                      size: 24,
                      keyboardType: TextInputType.number,
                      labelText: 'Total Value (Incl. GST)',
                      obscureText: false,
                      controller: _totalValueController,
                      validator: (value) => null,
                      enabled: false,
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildImageSelector("Invoice Photo", _vehicleImage, () => _handleImagePick(true)),
                        _buildPdfSelector("Invoice PDF", _invoicePdf, _handlePdfPick),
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
                      child: Text("Save", style: TextStyle(fontSize: 16.sp)),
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
            color: image != null ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            border: Border.all(color: image != null ? Colors.green : Colors.grey, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(onPressed: onTap, icon: Icon(image != null ? Icons.check_circle : Icons.image, size: 36)),
        ),
      ],
    );
  }

  Widget _buildPdfSelector(String label, File? pdfFile, VoidCallback onTap) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: pdfFile != null ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            border: Border.all(color: pdfFile != null ? Colors.green : Colors.grey, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            onPressed: onTap,
            icon: Icon(pdfFile != null ? Icons.check_circle : Icons.picture_as_pdf, size: 36),
          ),
        ),
      ],
    );
  }
}
