import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mse_02/Widget/FuelType/text_fields.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../Api/WhatsAppSupport.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';
import '../User/auth_text_fields.dart';

class FuelType extends StatefulWidget {
  final String screenTitle;
  final VoidCallback onSave;
  final TextEditingController descController;
  final TextEditingController rateController;
  final TextEditingController gstController;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final String? saveButtonText;
  final bool showCancelButton;
  final VoidCallback? onCancel;

  const FuelType({
    super.key,
    required this.screenTitle,
    required this.onSave,
    required this.descController,
    required this.rateController,
    required this.gstController,
    required this.isActive,
    required this.onActiveChanged,
    this.saveButtonText,
    this.showCancelButton = false,
    this.onCancel,
  });

  @override
  State<FuelType> createState() => _FuelTypeState();
}

class _FuelTypeState extends State<FuelType> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave();
    }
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Text(
                "Description",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              AuthTextField(
                size: 15,
                icon: Icons.description,
                keyboardType: TextInputType.text,
                labelText: "Description",
                obscureText: false,
                controller: widget.descController,
                validator: (value) {
                  if (value?.isEmpty ?? true)
                    return 'Please enter your description.';
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              Text(
                "Rate",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              PriceTextField(
                size: 15,
                icon: Icons.price_change,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                labelText: "Rate",
                obscureText: false,
                controller: widget.rateController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your Rate.';
                  final rate = double.tryParse(value!);
                  if (rate == null) return 'Enter a valid number';
                  if (rate < 0) return 'Rate cannot be negative';
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              Text(
                "GST",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              PriceTextField(
                size: 15,
                icon: Icons.price_change,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                labelText: "GST",
                obscureText: false,
                controller: widget.gstController,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your GST.';
                  final gst = double.tryParse(value!);
                  if (gst == null) return 'Enter a valid number';
                  if (gst < 0) return 'GST cannot be negative';
                  return null;
                },
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Active",
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Switch(
                    activeTrackColor: const Color(0xFF2ECC71),
                    value: widget.isActive,
                    onChanged: widget.onActiveChanged,
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              // Buttons Row
              Row(
                children: [
                  if (widget.showCancelButton && widget.onCancel != null) ...[
                    Expanded(
                      child: ElevatedButton(
                        onPressed: widget.onCancel,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: const Color(0xFF5D5B8D),
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        widget.saveButtonText ?? 'Save',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
