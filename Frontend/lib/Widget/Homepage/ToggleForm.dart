import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/whatsAppsupport.dart';
import '../../Helper/showTopSnackBar.dart';
import '../Auth/auth_heading.dart';
import '../Bar/appbar.dart';
import '../Drawer/custom_drawer.dart';
import 'role_text_fields.dart';

class ToggleFormScreen extends StatefulWidget {
  final String screenTitle;
  final String inputLabel;
  final String inputHint;
  final TextEditingController controller;
  final List<Map<String, dynamic>> items;
  final Map<String, bool> toggles;
  final VoidCallback onSave;
  final Function(String id, String description) onEdit;
  final void Function(String id) onDelete;
  final Function()? onCancel;
  final bool isEditMode;
  final String saveButtonLabel;
  // Add this new callback parameter
  final Function(String id, bool isActive)? onToggleChanged;

  ToggleFormScreen({
    super.key,
    required this.screenTitle,
    required this.inputLabel,
    required this.inputHint,
    required this.controller,
    required this.items,
    required this.toggles,
    required this.onSave,
    required this.onEdit,
    required this.onDelete,
    this.onCancel,
    this.isEditMode = false,
    this.saveButtonLabel = "Save",
    this.onToggleChanged, // New parameter
  });

  @override
  _ToggleFormScreenState createState() => _ToggleFormScreenState();
}

class _ToggleFormScreenState extends State<ToggleFormScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isSuccess = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      drawer: CustomDrawer(),
      appBar: MyAppBar(
        scaffoldKey: _scaffoldKey,
        title: widget.screenTitle,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(4.w),
        child: Form(
          key: _formKey, // Attach the form key here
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
                widget.inputLabel,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                ),
              ),
              RoleTextFields(
                controller: widget.controller,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please Enter a Value';
                  }
                  return null;
                },
              ),
              SizedBox(height: 3.h),
              Container(
                padding: EdgeInsets.all(2.w),
                color: Colors.blue.shade100,
                width: double.infinity,
                height: 6.h,
                child: Center(
                  child: Text(
                    widget.inputLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.items.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  final String description = item['description'];
                  final String active = item['active'];
                  final String id = item['id'].toString();
                  return ListTile(
                    title: Row(
                      children: [
                        Text(
                          '${index + 1}.',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                        SizedBox(
                          width: 3.w,
                        ),
                        Flexible(
                          child: Text(
                            description,
                            softWrap: true,
                            style: TextStyle(fontSize: 16.sp),
                          ),
                        ),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 45.w,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Switch(
                            value: active == 'Y',
                            activeTrackColor: const Color(0xFF2ECC71),
                            onChanged: (value) {
                              // THIS IS THE KEY CHANGE
                              // Instead of directly modifying the item and using markNeedsBuild,
                              // notify the parent through the callback
                              if (widget.onToggleChanged != null) {
                                widget.onToggleChanged!(id, value);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              widget.onEdit(id, description);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => widget.onDelete(id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 6.h,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState?.validate() ?? false) {
                            widget.onSave();
                            setState(() {
                              _isSuccess = true;
                            });
                            showTopMessage(context, 'Saved successfully!');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5D5B8D),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          widget.saveButtonLabel,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
                  if (widget.isEditMode && widget.onCancel != null) ...[
                    SizedBox(width: 4.w),
                    Expanded(
                      child: SizedBox(
                        height: 6.h,
                        child: ElevatedButton(
                          onPressed: widget.onCancel,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            "Cancel",
                            style: TextStyle(fontSize: 16.sp),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
