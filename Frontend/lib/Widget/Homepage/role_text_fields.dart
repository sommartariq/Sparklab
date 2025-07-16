import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class RoleTextFields extends StatelessWidget {
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  RoleTextFields({
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.none,
      autofocus: false,
      style: TextStyle(
        fontSize: 16.sp,
      ),
      textAlignVertical: TextAlignVertical.center,
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIconColor: const Color(0xff00205c),
        labelStyle: TextStyle(
          fontFamily: 'Poppins', // Use the locally bundled font
          fontSize: 16.sp,
          color: Colors.black,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
