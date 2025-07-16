import 'package:flutter/material.dart';

class AuthPassField extends StatefulWidget {
  final TextInputType keyboardType;
  final String labelText;
  final IconData icon;
  final double size;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  AuthPassField({
    required this.icon,
    required this.keyboardType,
    required this.size,
    required this.labelText,
    required this.controller,
    this.validator,
  });

  @override
  State<AuthPassField> createState() => _AuthPassFieldState();
}

class _AuthPassFieldState extends State<AuthPassField> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.none,
      obscureText: !_isPasswordVisible,
      autofocus: false,
      style: TextStyle(fontSize: 14),
      keyboardType: widget.keyboardType,
      textAlignVertical: TextAlignVertical.center,
      controller: widget.controller,
      validator: widget.validator,
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIcon: Icon(
          widget.icon,
          size: widget.size,
        ),
        prefixIconColor: const Color(0xff00205c),
        label: Text(
          widget.labelText,
        ),
        labelStyle: TextStyle(fontSize: 14, color: Colors.black),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        ),
      ),
    );
  }
}
