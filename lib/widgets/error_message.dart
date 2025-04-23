import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// Utility class for showing error messages
class ErrorMessage {
  /// Show an error message as a snackbar
  static void show(BuildContext context, {required String message}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// A widget to display validation errors in a user-friendly way
class ValidationErrorDisplay extends StatelessWidget {
  final Map<String, List<String>> errors;
  final VoidCallback? onDismiss;

  const ValidationErrorDisplay({super.key, required this.errors, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: AppTheme.meaRed.withValues(red: AppTheme.meaRed.r / 255, green: AppTheme.meaRed.g / 255, blue: AppTheme.meaRed.b / 255, alpha: 0.5), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with dismiss button
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppTheme.meaRed, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Please correct the following errors:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.meaRed,
                    fontSize: 14,
                  ),
                ),
              ),
              if (onDismiss != null)
                InkWell(
                  onTap: onDismiss,
                  child: const Icon(
                    Icons.close,
                    color: AppTheme.meaRed,
                    size: 18,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // List of errors
          ...errors.entries.map((entry) {
            final fieldName = _formatFieldName(entry.key);
            final errorMessages = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fieldName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      fontSize: 13,
                    ),
                  ),
                  ...errorMessages.map(
                    (message) => Padding(
                      padding: const EdgeInsets.only(left: 8, top: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(color: AppTheme.meaRed),
                          ),
                          Expanded(
                            child: Text(
                              message,
                              style: TextStyle(
                                color: Colors.black.withValues(red: 0, green: 0, blue: 0, alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Format field name to be more user-friendly
  /// Converts snake_case or camelCase to Title Case with spaces
  String _formatFieldName(String fieldName) {
    // Replace underscores with spaces
    String formatted = fieldName.replaceAll('_', ' ');

    // Insert space before capital letters (for camelCase)
    formatted = formatted.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match.group(1)} ${match.group(2)}',
    );

    // Capitalize first letter of each word
    formatted = formatted
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1);
        })
        .join(' ');

    return formatted;
  }
}

/// A widget to display a single error message
class ErrorMessageWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const ErrorMessageWidget({super.key, required this.message, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: AppTheme.meaRed.withValues(red: AppTheme.meaRed.r / 255, green: AppTheme.meaRed.g / 255, blue: AppTheme.meaRed.b / 255, alpha: 0.5), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppTheme.meaRed, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.black.withValues(red: 0, green: 0, blue: 0, alpha: 0.8)),
            ),
          ),
          if (onDismiss != null)
            InkWell(
              onTap: onDismiss,
              child: const Icon(Icons.close, color: AppTheme.meaRed, size: 18),
            ),
        ],
      ),
    );
  }
}

/// Extension to handle API error responses
extension ApiErrorHandling on Map<String, dynamic> {
  /// Convert API error response to validation errors map
  Map<String, List<String>> toValidationErrors() {
    final result = <String, List<String>>{};

    forEach((key, value) {
      if (value is List) {
        result[key] = List<String>.from(value.map((e) => e.toString()));
      } else if (value is String) {
        result[key] = [value];
      }
    });

    return result;
  }
}
