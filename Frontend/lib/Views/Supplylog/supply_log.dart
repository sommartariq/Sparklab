import 'package:flutter/material.dart';
import 'dart:io';

import '../../Api/supplylog.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Notification/notification.dart';
import '../../Widget/Supplylog/supply_log_sheet.dart';

class AddSupplyLog extends StatefulWidget {
  final Map<String, dynamic>? existingLog;
  const AddSupplyLog({super.key, this.existingLog});

  @override
  State<AddSupplyLog> createState() => _AddSupplyLogState();
}

class _AddSupplyLogState extends State<AddSupplyLog> {
  final SupplylogApi _supplylogApi = SupplylogApi();
  bool get isEditMode => widget.existingLog != null;
  bool _isLoading = false;
  File? _vehicleImage;
  File? _weighSlipImage;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    // Load existing images if editing
    if (isEditMode) {
      final vehiclePath = widget.existingLog?['vehiclephoto'];
      final weightSlipPath = widget.existingLog?['weightslip'];

      if (vehiclePath != null && vehiclePath.isNotEmpty) {
        _vehicleImage = File(vehiclePath); // Adjust this for network use
      }
      if (weightSlipPath != null && weightSlipPath.isNotEmpty) {
        _weighSlipImage = File(weightSlipPath); // Adjust for network use
      }
    }
  }

  Future<void> _handleSave({
    required String date,
    required String vehicleNumber,
    required String vehicleWeight,
    required String vendor,
    required String locationId,
    required String fueltypeId,
    required String rate,
    required File? vehicleImage,
    required File? weighSlipImage,
  }) async {
    if (date.isEmpty ||
        vehicleNumber.isEmpty ||
        vehicleWeight.isEmpty ||
        vendor.isEmpty ||
        locationId.isEmpty ||
        fueltypeId.isEmpty ||
        rate.isEmpty ||
        vehicleImage == null ||
        weighSlipImage == null) {
      String errorMessage = 'Please complete the following:\n';
      List<String> missingFields = [];

      if (date.isEmpty) missingFields.add('• Select date');
      if (vehicleNumber.isEmpty) missingFields.add('• Enter vehicle number');
      if (vehicleWeight.isEmpty) missingFields.add('• Enter vehicle weight');
      if (vendor.isEmpty) missingFields.add('• Select vendor');
      if (locationId.isEmpty) missingFields.add('• Select location');
      if (fueltypeId.isEmpty) missingFields.add('• Select fuel type');
      if (rate.isEmpty) missingFields.add('• Enter rate');
      if (vehicleImage == null) missingFields.add('• Take vehicle photo');
      if (weighSlipImage == null) missingFields.add('• Take weight slip photo');

      errorMessage += missingFields.join('\n');

      showTopMessage(context, errorMessage, isError: true);
      return;
    }

    if (double.tryParse(vehicleWeight) == null) {
      showTopMessage(
          context, "Please enter a valid vehicle weight (numbers only)",
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isEditMode) {
        final id = widget.existingLog!['id'].toString();
        final paidAmount =
            widget.existingLog?['paid_amount']?.toString() ?? "0";

        await _supplylogApi.editSupplyLog(
          id,
          date,
          vehicleNumber,
          vehicleWeight,
          vendor,
          locationId,
          fueltypeId,
          rate,
          paidAmount,
          vehicleImage,
          weighSlipImage,
        );
      } else {
        await _supplylogApi.createSupplyLog(
          date,
          vehicleNumber,
          vehicleWeight,
          vendor,
          locationId,
          fueltypeId,
          rate,
          vehicleImage,
          weighSlipImage,
        );
      }

      await _notificationService.notifyRolesOnVendorSave(
        vendorName: vendor,
        vehicleNumber: vehicleNumber,
        isNew: !isEditMode,
        roleIds: [13, 17],
      );

      showTopMessage(
              context,
              isEditMode
                  ? "Supply log updated successfully!"
                  : "Supply log created successfully!")
          .then(
        (_) => Navigator.of(context).pop(),
      );
    } catch (e) {
      showTopMessage(context, "Error: ${e.toString()}", isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SupplyLogSheet(
          screenTitle: isEditMode ? "Edit Supply Log" : "Add Supply Log",
          onSave: _handleSave,
          initialDate: widget.existingLog?['date']?.toString().split('T')[0],
          initialVehicleNumber:
              widget.existingLog?['vehiclenumber']?.toString(),
          initialVehicleWeight:
              widget.existingLog?['vehicleweight']?.toString(),
          initialVendorId: widget.existingLog?['vendor_id']?.toString(),
          initialLocationId: widget.existingLog?['location_id']?.toString(),
          initialFueltypeId: widget.existingLog?['fueltype_id']?.toString(),
          initialRate: widget.existingLog?['rate']?.toString(),
          initialVehicleImage: _vehicleImage,
          initialWeighSlipImage: _weighSlipImage,
        ),
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
