import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class AuthTextField extends StatelessWidget {
  final TextInputType keyboardType;
  final String labelText;
  final bool obscureText;
  final IconData icon;
  final double size;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function(String)? onFieldSubmitted;

  AuthTextField({
    required this.icon,
    required this.keyboardType,
    required this.size,
    required this.labelText,
    required this.obscureText,
    required this.controller,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      textAlign: TextAlign.start,
      textInputAction: textInputAction ?? TextInputAction.none,
      obscureText: obscureText,
      autofocus: false,
      style: TextStyle(fontSize: 16.sp),
      keyboardType: keyboardType,
      textAlignVertical: TextAlignVertical.center,
      controller: controller,
      validator: validator,
      focusNode: focusNode,
      onFieldSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIcon: Icon(
          icon,
          size: size,
        ),
        prefixIconColor: const Color(0xff00205c),
        label: Text(labelText),
        labelStyle: TextStyle(fontSize: 16.sp, color: Colors.black),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
