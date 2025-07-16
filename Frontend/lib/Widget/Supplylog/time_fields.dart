import 'package:flutter/material.dart';

class TimeField extends StatelessWidget {
  final IconData icon;
  final double size;
  final String labelText;
  final TextEditingController controller;

  const TimeField({
    Key? key,
    required this.icon,
    required this.size,
    required this.labelText,
    required this.controller,
  }) : super(key: key);

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: true,
      controller: controller,
      onTap: () => _selectTime(context),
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
      style: const TextStyle(fontSize: 14),
    );
  }
}
