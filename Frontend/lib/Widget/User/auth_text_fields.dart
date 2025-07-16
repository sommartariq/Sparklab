import 'package:flutter/material.dart';

class AuthTextField extends StatelessWidget {
  final TextInputType keyboardType;
  final String labelText;
  final bool obscureText;
  final IconData icon;
  final double size;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  AuthTextField({
    required this.icon,
    required this.keyboardType,
    required this.size,
    required this.labelText,
    required this.obscureText,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.none,
      obscureText: obscureText,
      autofocus: false,
      style: TextStyle(fontSize: 14),
      keyboardType: keyboardType,
      textAlignVertical: TextAlignVertical.center,
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
          fillColor: const Color(0xffE7E7F2),
          filled: true,
          prefixIcon: Icon(
            icon,
            size: size,
          ),
          prefixIconColor: const Color(0xff00205c),
          label: Text(
            labelText,
          ),
          labelStyle: TextStyle(fontSize: 14, color: Colors.black),
          floatingLabelBehavior: FloatingLabelBehavior.never,
          border: OutlineInputBorder(
              borderSide: BorderSide.none,
              borderRadius: BorderRadius.circular(10))),
    );
  }
}
