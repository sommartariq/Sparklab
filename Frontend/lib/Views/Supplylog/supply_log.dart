import 'package:flutter/material.dart';
import 'dart:io';

import '../../Api/supplierledger.dart';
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
  final ledgerApi _supplierLedgerApi = ledgerApi();
  bool get isEditMode => widget.existingLog != null;
  bool _isLoading = false;
  File? _vehicleImage;
  File? _invoicePDF;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final vehiclePath = widget.existingLog?['vehiclephoto'];
      final invoicePath = widget.existingLog?['invoicepdf'];

      if (vehiclePath != null && vehiclePath.isNotEmpty) {
        _vehicleImage = File(vehiclePath); // vehicle photo
      }

      if (invoicePath != null && invoicePath.isNotEmpty) {
        _invoicePDF = File(invoicePath); // invoice pdf
      }
    }
  }

  String removeCommas(String value) {
    return value.replaceAll(",", "");
  }

  Future<void> _handleSave({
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
  }) async {
    if (date.isEmpty ||
        invoicenumber.isEmpty ||
        quantity.isEmpty ||
        vendor.isEmpty ||
        locationId.isEmpty ||
        fueltypeId.isEmpty ||
        rate.isEmpty ||
        value.isEmpty ||
        gst.isEmpty ||
        gstAmount.isEmpty ||
        totalValue.isEmpty ||
        vehicleImage == null ||
        invoicepdf == null) {
      String errorMessage = 'Please complete the following:\n';
      List<String> missingFields = [];

      if (date.isEmpty) missingFields.add('• Select date');
      if (invoicenumber.isEmpty) missingFields.add('• Enter invoice number');
      if (quantity.isEmpty) missingFields.add('• Enter Quantity');
      if (vendor.isEmpty) missingFields.add('• Select vendor');
      if (locationId.isEmpty) missingFields.add('• Select location');
      if (fueltypeId.isEmpty) missingFields.add('• Select fuel type');
      if (rate.isEmpty) missingFields.add('• Enter rate');
      if (value.isEmpty) missingFields.add('• Enter value');
      if (gst.isEmpty) missingFields.add('• Enter GST');
      if (gstAmount.isEmpty) missingFields.add('• Enter GST amount');
      if (totalValue.isEmpty) missingFields.add('• Enter total value');
      if (invoicepdf == null) missingFields.add('• upload vehicle pdf file');

      showTopMessage(context, errorMessage, isError: true);
      return;
    }

    if (double.tryParse(quantity) == null) {
      showTopMessage(context, "Please enter a valid quantity (numbers only)",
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
          invoicenumber,
          quantity,
          vendor,
          locationId,
          fueltypeId,
          rate,
          paidAmount,
          value,
          gst,
          gstAmount,
          totalValue,
          vehicleImage,
          invoicepdf,
        );
      } else {
        await Future.wait([
          _supplylogApi.createSupplyLog(
            date,
            invoicenumber,
            quantity,
            vendor,
            locationId,
            fueltypeId,
            rate,
            value,
            gst,
            gstAmount,
            totalValue,
            vehicleImage,
            invoicepdf,
          ),
        ]);
        await _supplierLedgerApi.createSupplierLedger(
          date,
          invoicenumber,
          quantity,
          vendor,
          locationId,
          fueltypeId,
          rate,
          value,
          gst,
          gstAmount,
          totalValue,
          "0",
        );
      }

      // await _notificationService.notifyRolesOnVendorSave(
      //   vendorName: vendor,
      //   invoicenumber: invoicenumber,
      //   isNew: !isEditMode,
      //   roleIds: [13, 17],
      // );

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
          initialinvoicenumber:
              widget.existingLog?['invoicenumber']?.toString(),
          initialVendorId: widget.existingLog?['vendor_id']?.toString(),
          initialLocationId: widget.existingLog?['location_id']?.toString(),
          initialFueltypeId: widget.existingLog?['fueltype_id']?.toString(),
          initialRate: widget.existingLog?['rate']?.toString(),
          initialVehicleImage: _vehicleImage,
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
