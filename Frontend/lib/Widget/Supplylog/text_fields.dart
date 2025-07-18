import 'package:flutter/material.dart';

class SimpleTextField extends StatelessWidget {
  final TextInputType keyboardType;
  final String labelText;
  final bool obscureText;
  final IconData icon;
  final double size;
  final bool enabled;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  const SimpleTextField({
    Key? key,
    required this.icon,
    required this.keyboardType,
    required this.size,
    required this.labelText,
    required this.obscureText,
    required this.controller,
    this.validator,
    required this.enabled,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.characters,
      obscureText: obscureText,
      validator: validator,
      style: const TextStyle(fontSize: 14),
      enabled: enabled,
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIcon: Icon(
          icon,
          size: size,
        ),
        prefixIconColor: const Color(0xff00205c),
        labelText: labelText,
        labelStyle: const TextStyle(fontSize: 14, color: Colors.black),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
