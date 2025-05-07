import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// A reusable text field with keyboard actions toolbar that shows a "Done" button
/// above the keyboard for multiline text fields.
class KeyboardActionsTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String labelText;
  final String? hintText;
  final bool isRequired;
  final int maxLines;
  final TextInputType keyboardType;
  final FormFieldValidator<String>? validator;
  final bool alignLabelWithHint;
  final Color doneButtonColor;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? style;

  const KeyboardActionsTextField({
    Key? key,
    required this.controller,
    required this.focusNode,
    required this.labelText,
    this.hintText,
    this.isRequired = false,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.alignLabelWithHint = false,
    this.doneButtonColor = Colors.blue,
    this.contentPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    this.style,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return KeyboardActions(
      config: _buildKeyboardActionsConfig(context),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        style: style ?? GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          labelStyle: GoogleFonts.poppins(fontSize: 14),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
          ),
          contentPadding: contentPadding,
          prefixText: isRequired ? '*' : null,
          prefixStyle: isRequired ? const TextStyle(color: Colors.red) : null,
          alignLabelWithHint: alignLabelWithHint,
        ),
        maxLines: maxLines,
        keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
        validator: validator,
      ),
    );
  }

  /// Configure the keyboard actions toolbar
  KeyboardActionsConfig _buildKeyboardActionsConfig(BuildContext context) {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: Colors.grey[200],
      nextFocus: false,
      actions: [
        KeyboardActionsItem(
          focusNode: focusNode,
          toolbarButtons: [
            (node) {
              return GestureDetector(
                onTap: () => node.unfocus(),
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Text(
                    'Done',
                    style: TextStyle(
                      color: doneButtonColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ],
        ),
      ],
    );
  }
}

/// A wrapper widget that provides keyboard actions for multiple text fields
class KeyboardActionsForm extends StatelessWidget {
  final List<KeyboardActionsItem> actions;
  final Widget child;
  final Color keyboardBarColor;

  const KeyboardActionsForm({
    Key? key,
    required this.actions,
    required this.child,
    this.keyboardBarColor = const Color(0xFFEEEEEE),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return KeyboardActions(
      config: KeyboardActionsConfig(
        keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
        keyboardBarColor: keyboardBarColor,
        nextFocus: false,
        actions: actions,
      ),
      child: child,
    );
  }

  /// Helper method to create a keyboard action item with a done button
  static KeyboardActionsItem doneButton(
    FocusNode focusNode, {
    Color doneButtonColor = Colors.blue,
  }) {
    return KeyboardActionsItem(
      focusNode: focusNode,
      toolbarButtons: [
        (node) {
          return GestureDetector(
            onTap: () => node.unfocus(),
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(
                'Done',
                style: TextStyle(
                  color: doneButtonColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ],
    );
  }
}
