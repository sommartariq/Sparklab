import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

Future<void> showTopMessage(BuildContext context, String message,
    {bool isError = false}) {
  return Flushbar(
    message: message,
    duration: const Duration(seconds: 5),
    flushbarPosition: FlushbarPosition.TOP,
    backgroundColor: isError ? Colors.redAccent : Colors.green,
    margin: const EdgeInsets.all(8),
    borderRadius: BorderRadius.circular(8),
  ).show(context);
}
