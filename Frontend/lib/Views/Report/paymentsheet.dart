import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

import '../../Api/Payment.dart';
import '../../Helper/showTopSnackBar.dart';
import '../../Widget/Supplylog/payment.dart';

class AddPayment extends StatefulWidget {
  final Map<String, dynamic>? existingLog;
  const AddPayment({super.key, this.existingLog});

  @override
  State<AddPayment> createState() => _AddPaymentState();
}

class _AddPaymentState extends State<AddPayment> {
  final GlobalKey<PaymentSheetState> _paymentSheetKey =
      GlobalKey<PaymentSheetState>();

  final PaymentlogApi _paymentlogApi = PaymentlogApi();
  bool get isEditMode => widget.existingLog != null;
  bool _isLoading = false;
  File? _chequeImage;
  File? _chequePdf;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final chequePath = widget.existingLog?['chequeImage'];
      final invoicePath = widget.existingLog?['chequePdf'];

      if (chequePath != null && chequePath.isNotEmpty) {
        _chequeImage = File(chequePath);
      }

      if (invoicePath != null && invoicePath.isNotEmpty) {
        _chequePdf = File(invoicePath);
      }
    }
  }

  String removeCommas(String value) {
    return value.replaceAll(",", "");
  }

  Future<void> _handleSave({
    required String date,
    required String chequeno,
    required String vendor,
    required String chequeamount,
    required File? chequeImage,
    required File? chequePdf,
  }) async {
    if (date.isEmpty ||
        chequeno.isEmpty ||
        vendor.isEmpty ||
        chequeamount.isEmpty ||
        chequeImage == null) {
      String errorMessage = 'Please complete the following:\n';
      List<String> missingFields = [];

      if (date.isEmpty) missingFields.add('• Select date');
      if (chequeno.isEmpty) missingFields.add('• Enter cheque number');
      if (vendor.isEmpty) missingFields.add('• Select vendor_id');
      if (chequeamount.isEmpty) missingFields.add('• Enter cheque amount');
      if (chequeImage == null) missingFields.add('• Upload cheque Image');

      showTopMessage(context, errorMessage + missingFields.join('\n'),
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isEditMode) {
        final id = widget.existingLog!['id'].toString();

        await _paymentlogApi.editPaymentLog(
          id,
          date,
          chequeno,
          vendor,
          chequeamount,
          chequePdf,
          chequeImage,
        );
      } else {
        await Future.wait([
          _paymentlogApi.createPaymentLog(
            date,
            chequeno,
            vendor,
            chequeamount,
            chequePdf,
            chequeImage,
          ),
        ]);
      }

      showTopMessage(
        context,
        isEditMode
            ? "Payment log updated successfully!"
            : "Payment log created successfully!",
      ).then((_) {
        if (!isEditMode) {
          _paymentSheetKey.currentState?.resetForm();
          setState(() {
            _chequeImage = null;
            _chequePdf = null;
          });
        }
        Get.offNamed('/payment');
      });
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
        PaymentSheet(
          key: _paymentSheetKey,
          screenTitle: isEditMode ? "Edit Payment Log" : "Add Payment Log",
          onSave: _handleSave,
          initialDate: widget.existingLog?['date']?.toString().split('T')[0],
          initialchequeno: widget.existingLog?['chequeno']?.toString() ?? '',
          initialVendorId: widget.existingLog?['vendor_id']?.toString() ?? '',
          initialchequeamount:
              widget.existingLog?['chequeAmount']?.toString() ?? '',
          initialChequeImage: _chequeImage,
          initialChequePdf: _chequePdf,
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
