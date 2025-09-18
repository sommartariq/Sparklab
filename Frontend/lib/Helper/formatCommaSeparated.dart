import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Example: "10000000" → "10,000,000"
String formatCommaSeparated(String input) {
  if (input.isEmpty) return '';
  final number = int.tryParse(input.replaceAll(',', ''));
  if (number == null) return input;

  final formatter = NumberFormat.decimalPattern('en_US');
  return formatter.format(number);
}

void commaFormatter(TextEditingController controller, {String? initial}) {
  if (initial != null) {
    controller.text = initial;
  }

  controller.addListener(() {
    final rawText = controller.text.replaceAll(',', '');
    if (rawText.isEmpty) return;

    final formatted = formatCommaSeparated(rawText);
    if (formatted != controller.text) {
      final cursorPos = formatted.length;
      controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: cursorPos),
      );
    }
  });
}
