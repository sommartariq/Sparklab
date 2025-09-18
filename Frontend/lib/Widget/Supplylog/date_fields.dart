import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateField extends StatelessWidget {
  final IconData icon;
  final double size;
  final String labelText;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onDateChanged; // ✅ callback add

  DateField({
    required this.icon,
    required this.size,
    required this.labelText,
    required this.controller,
    this.validator,
    this.onDateChanged,
  });

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);

      // ✅ Trigger calculation
      if (onDateChanged != null) {
        onDateChanged!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      readOnly: true,
      onTap: () => _selectDate(context),
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        fillColor: const Color(0xffE7E7F2),
        filled: true,
        prefixIcon: Icon(icon, size: size),
        prefixIconColor: const Color(0xff00205c),
        label: Text(labelText),
        labelStyle: const TextStyle(fontSize: 14, color: Colors.black),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
