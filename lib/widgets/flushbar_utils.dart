import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

Future<void> showErrorFlushbar(BuildContext context, String message) async {
  await Flushbar(
    message: message,
    duration: const Duration(seconds: 2),
    backgroundColor: Colors.redAccent,
    margin: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(8),
    flushbarPosition: FlushbarPosition.TOP,
    icon: const Icon(Icons.error_outline, color: Colors.white),
    messageColor: Colors.white,
    messageSize: 16,
    animationDuration: const Duration(milliseconds: 350),
  ).show(context);
}

Future<void> showSuccessFlushbar(BuildContext context, String message) async {
  await Flushbar(
    message: message,
    duration: const Duration(seconds: 2),
    backgroundColor: Colors.green,
    margin: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(8),
    flushbarPosition: FlushbarPosition.TOP,
    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
    messageColor: Colors.white,
    messageSize: 16,
    animationDuration: const Duration(milliseconds: 350),
  ).show(context);
}
