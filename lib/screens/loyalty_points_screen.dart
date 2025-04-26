import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:mea_mobile/services/api/receipts_service.dart';

import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';

class LoyaltyPointsScreen extends StatelessWidget {
  const LoyaltyPointsScreen({super.key});

  /// Static method to get just the content without the wrapper
  /// This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const LoyaltyPointsContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'LOYALTY PTS.',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: getContent(),
    );
  }
}

class LoyaltyPointsContent extends StatefulWidget {
  const LoyaltyPointsContent({super.key});

  @override
  State<LoyaltyPointsContent> createState() => _LoyaltyPointsContentState();
}

class _LoyaltyPointsContentState extends State<LoyaltyPointsContent> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _attachReceipt() async {
    if (_imageFile == null) return;
    setState(() {
      _isUploading = true;
    });
    try {
      await ReceiptsService.uploadReceipt(imageFile: _imageFile!);
      if (mounted) {
        showSuccessFlushbar(context, 'Receipt attached!');
        setState(() {
          _imageFile = null;
        });
      }
    } catch (e) {
      if (mounted) {
        showErrorFlushbar(context, 'Failed to upload receipt: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BlueInfoBanner(
          type: BannerType.loyalty,
          loyaltyPoints: 0,
          showButton: false,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'ATTACH RECEIPT TO GAIN YOUR POINTS',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 70,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400, width: 1.2),
                    color: Colors.white,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text(
                            _imageFile == null
                                ? 'ATTACH RECEIPT'
                                : 'Receipt Selected',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _pickImage,
                        child: Text(
                          _imageFile == null ? 'Choose Image' : 'Change',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey[700],
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () {
                  if (_imageFile == null && !_isUploading) {
                    showErrorFlushbar(context, 'Please attach the receipt');
                  }
                },
                child: AbsorbPointer(
                  absorbing: _imageFile == null || _isUploading,
                  child: ElevatedButton(
                    onPressed:
                        _imageFile != null && !_isUploading
                            ? _attachReceipt
                            : null,
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith<Color>((
                        Set<WidgetState> states,
                      ) {
                        return AppTheme.meaGreen;
                      }),
                      foregroundColor: WidgetStateProperty.all<Color>(
                        Colors.white,
                      ),
                      shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      padding: WidgetStateProperty.all<EdgeInsets>(
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                      ),
                    ),
                    child:
                        _isUploading
                            ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                            : Text(
                              'ATTACH',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
