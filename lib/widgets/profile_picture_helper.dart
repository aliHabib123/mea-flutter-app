import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// Shows the profile picture in full screen with hero animation and blurry background.
/// Supports both local file and network image.
Future<void> showProfilePictureFullScreen({
  required BuildContext context,
  String? localProfilePicturePath,
  String? networkProfilePictureUrl,
  String heroTag = 'profile_picture_hero',
}) async {
  if (localProfilePicturePath == null && networkProfilePictureUrl == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No profile picture available')),
    );
    return;
  }

  final screenWidth = MediaQuery.of(context).size.width;

  Widget imageWidget;
  if (localProfilePicturePath != null) {
    imageWidget = Hero(
      tag: heroTag,
      child: ClipOval(
        child: Image.file(
          File(localProfilePicturePath),
          width: screenWidth * 0.85,
          height: screenWidth * 0.85,
          fit: BoxFit.cover,
        ),
      ),
    );
  } else {
    imageWidget = Hero(
      tag: heroTag,
      child: ClipOval(
        child: Image.network(
          networkProfilePictureUrl!,
          width: screenWidth * 0.85,
          height: screenWidth * 0.85,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: screenWidth * 0.85,
              height: screenWidth * 0.85,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey,
              ),
              child: const Icon(Icons.person, color: AppTheme.meaRed, size: 80),
            );
          },
        ),
      ),
    );
  }

  await showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.75),
    builder: (context) {
      return GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: EdgeInsets.zero,
            child: Center(child: imageWidget),
          ),
        ),
      );
    },
  );
}
