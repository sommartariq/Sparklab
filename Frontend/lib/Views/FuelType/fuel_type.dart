import 'package:flutter/material.dart';
import 'package:mse_02/Views/FuelType/view_fuel_type.dart';
import '../../Api/fueltypes.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/FuelType/fuel_type.dart';

class FuelTypes extends StatefulWidget {
  // Add optional parameters for edit mode
  final Map<String, dynamic>? fuelTypeData;
  final bool isEditMode;

  const FuelTypes({
    super.key,
    this.fuelTypeData,
    this.isEditMode = false,
  });

  @override
  State<FuelTypes> createState() => _FuelTypesState();
}

class _FuelTypesState extends State<FuelTypes> {
  final FueltypesApiService _apiService = FueltypesApiService();

  late TextEditingController _descController;
  late TextEditingController _rateController;
  late TextEditingController _gstController;
  late bool _isActive;
  String? _editingId; // Store the ID when editing

  @override
  void initState() {
    super.initState();
    _descController = TextEditingController();
    _rateController = TextEditingController();
    _gstController = TextEditingController();
    _isActive = false;

    // If in edit mode, populate the fields with existing data
    if (widget.isEditMode && widget.fuelTypeData != null) {
      _editingId = widget.fuelTypeData!['id']?.toString();
      _descController.text = widget.fuelTypeData!['description'] ?? '';
      _rateController.text = widget.fuelTypeData!['rate']?.toString() ?? '';
      _gstController.text = widget.fuelTypeData!['gst']?.toString() ?? '';
      _isActive =
          widget.fuelTypeData!['active']?.toString().toUpperCase() == 'Y';
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    _rateController.dispose();
    _gstController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final description = _descController.text.trim();
    final rate = _rateController.text.trim();
    final gst = _gstController.text.trim();
    final active = _isActive ? "Y" : "N";

    // Basic validation
    if (description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a description"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (rate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a rate"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate rate is a number
    if (double.tryParse(rate) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter a valid rate"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      if (widget.isEditMode && _editingId != null) {
        await _apiService.updateFuelTypes(
            _editingId!, description, rate, gst, active);
        showTopMessage(context, 'Fuel type Updated successfully').then((_) {
          Navigator.of(context).pop(true);
        });
        return;
      } else {
        await _apiService.createFuelTypes(description, rate, gst, active);
        showTopMessage(context, 'Fuel type Created successfully');
        _descController.clear();
        _rateController.clear();
        _gstController.clear();
        setState(() {
          _isActive = false;
        });
      }
    } catch (e) {
      showTopMessage(context, 'Failed to create fuel type', isError: true);
    }
  }

  void _navigateToListScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const FuelTypesListScreen(),
      ),
    );
  }

  void _handleCancel() {
    if (widget.isEditMode) {
      // If in edit mode, navigate back
      Navigator.of(context).pop();
    } else {
      // If in create mode, clear the form
      _descController.clear();
      _rateController.clear();
      _gstController.clear();
      setState(() {
        _isActive = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FuelType(
          screenTitle: widget.isEditMode ? "Edit Fuel Type" : "Fuel Type",
          onSave: _handleSave,
          descController: _descController,
          rateController: _rateController,
          gstController: _gstController,
          isActive: _isActive,
          onActiveChanged: (val) => setState(() => _isActive = val),
          saveButtonText: widget.isEditMode ? "Update" : "Save",
          showCancelButton: widget.isEditMode,
          onCancel: widget.isEditMode ? _handleCancel : null,
        ),
        if (!widget.isEditMode)
          Positioned(
            bottom: 80,
            right: 20,
            child: FloatingActionButton(
              heroTag: "viewFuelTypes",
              onPressed: _navigateToListScreen,
              backgroundColor: Colors.green,
              tooltip: 'View All Fuel Types',
              child: Icon(Icons.list, color: Colors.white),
            ),
          ),
      ],
    );
  }
}
