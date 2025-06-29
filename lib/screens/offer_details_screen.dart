import 'package:flutter/material.dart';
import 'package:mea_mobile/models/offer_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class OfferDetailsScreen extends StatefulWidget {
  final OfferModel offer;

  const OfferDetailsScreen({super.key, required this.offer});

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen> {
  bool _isExpanded = false;
  final int _maxLines = 5;
  bool _showReadMore = false;
  bool _isImageLoading = true;
  bool _isLogoLoading = true;

  @override
  void initState() {
    super.initState();
    // Check if text is likely to need a read more button
    // This is a simple heuristic - if the text is longer than 300 characters
    // or has more than 5 lines, show the read more button
    if (widget.offer.text.length > 300 ||
        widget.offer.text.split('\n').length > _maxLines) {
      setState(() {
        _showReadMore = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.offer.companyName),
        backgroundColor: AppTheme.meaRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top spacing
            const SizedBox(height: 40),
            // Offer image with badge and logo
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Image with padding and shimmer loading effect
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        // Shimmer skeleton for image
                        if (_isImageLoading)
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 200,
                              width: double.infinity,
                              color: Colors.white,
                            ),
                          ),

                        // Actual image
                        Image.network(
                          widget.offer.imageUrl,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) {
                              // Image has finished loading
                              if (_isImageLoading) {
                                Future.microtask(() {
                                  if (mounted) {
                                    setState(() {
                                      _isImageLoading = false;
                                    });
                                  }
                                });
                              }
                              return child;
                            }
                            // Keep showing shimmer while loading
                            return const SizedBox.shrink();
                          },
                          errorBuilder: (context, error, stackTrace) {
                            // On error, stop showing loading shimmer
                            if (_isImageLoading) {
                              Future.microtask(() {
                                if (mounted) {
                                  setState(() {
                                    _isImageLoading = false;
                                  });
                                }
                              });
                            }
                            return Container(
                              height: 200,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 50,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Badge on top left
                // if (widget.offer.badgeText.isNotEmpty)
                //   Positioned(
                //     top: 10,
                //     left: 10,
                //     child: Container(
                //       padding: const EdgeInsets.symmetric(
                //         horizontal: 8 ,
                //         vertical: 8,
                //       ),
                //       decoration: BoxDecoration(
                //         color: _hexToColor(widget.offer.badgeBgColor),
                //         borderRadius: BorderRadius.circular(12),
                //       ),
                //       child: Text(
                //         widget.offer.badgeText,
                //         style: TextStyle(
                //           color: _hexToColor(widget.offer.badgeTextColor),
                //           fontSize: 12,
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ),
                //   ),

                // Company logo on top right with shimmer loading effect
                Positioned(
                  top: -20,
                  right: 30,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(25),
                          blurRadius: 5,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Shimmer skeleton for logo
                        if (_isLogoLoading)
                          Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),

                        // Actual logo
                        ClipOval(
                          child: Image.network(
                            widget.offer.companyLogoUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                // Logo has finished loading
                                if (_isLogoLoading) {
                                  Future.microtask(() {
                                    if (mounted) {
                                      setState(() {
                                        _isLogoLoading = false;
                                      });
                                    }
                                  });
                                }
                                return child;
                              }
                              // Keep showing shimmer while loading
                              return const SizedBox.shrink();
                            },
                            errorBuilder: (context, error, stackTrace) {
                              // On error, stop showing loading shimmer
                              if (_isLogoLoading) {
                                Future.microtask(() {
                                  if (mounted) {
                                    setState(() {
                                      _isLogoLoading = false;
                                    });
                                  }
                                });
                              }
                              return const Center(
                                child: Icon(Icons.business, size: 36),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Content padding
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16.0,
                24.0,
                16.0,
                16.0,
              ), // Increased top padding
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.offer.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Company name and location
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Name: ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: widget.offer.companyName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Location: ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        TextSpan(
                          text: widget.offer.companyLocation,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.offer.companyPhone.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Phone: ',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: widget.offer.companyPhone,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Instagram field removed from here - will be added as an icon below
                  const SizedBox(height: 30),

                  // Offer description with read more functionality
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.offer.text,
                        maxLines: _isExpanded ? null : _maxLines,
                        overflow:
                            _isExpanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF666666),
                        ),
                      ),
                      if (_showReadMore)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Text(
                              _isExpanded ? 'Read Less' : 'Read More',
                              style: TextStyle(
                                color: AppTheme.meaRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Instagram button - only show if available
                  if (widget.offer.instagram != null &&
                      widget.offer.instagram!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: InkWell(
                        onTap: () => _openInstagram(widget.offer.instagram!),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          decoration: BoxDecoration(
                            color: AppTheme.meaBlue,
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // Rounded pill-shaped button
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Instagram icon
                              const FaIcon(
                                FontAwesomeIcons.instagram,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              // Text is now inside the button
                              const Text(
                                'Follow on Instagram',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const Divider(thickness: 1),
                  const SizedBox(height: 16),

                  // Book Now section title
                  const Text(
                    'Ready to Book?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Book Now description
                  const Text(
                    'Contact the company directly via WhatsApp to book this offer.',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),

                  const SizedBox(height: 16),

                  // WhatsApp button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed:
                            () => _openWhatsApp(widget.offer.companyPhone),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRedSecondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'BOOK NOW',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom padding
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Removed _buildInfoRow method as it's no longer needed

  // We don't need the download image helper anymore since we'll include the image URL in the message

  void _openWhatsApp(String phoneNumber) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      // Get current user information
      final authService = AuthService();
      final UserModel? currentUser = await authService.getCurrentUser();

      // Remove loading indicator
      if (mounted) Navigator.of(context).pop();

      // Remove any non-numeric characters from the phone number
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

      if (cleanPhone.isEmpty) {
        // Show error if phone number is empty
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid phone number')));
        return;
      }

      // Create custom message with user information
      String message =
          "Hi, I saw your Ad on the Lebanese Cabin Crew Association App with the special discount, I want to book please.\n\n";
      message += "Here are my Info:\n";
      message += "Full Name: ${currentUser?.name ?? 'Not provided'}\n";
      message +=
          "Staff Number: ${currentUser?.staffNumber ?? 'Not provided'}\n\n";
      message += "Offer: ${widget.offer.title}\n";
      message += "Company: ${widget.offer.companyName}\n\n";

      // No need to include the image URL in the message

      // Create WhatsApp URL with the custom message
      final encodedMessage = Uri.encodeComponent(message);
      final Uri whatsappUri = Uri.parse(
        'https://wa.me/$cleanPhone?text=$encodedMessage',
      );

      // Launch WhatsApp
      if (!await launchUrl(whatsappUri, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open WhatsApp')),
          );
        }
      }
    } catch (e) {
      // Remove loading indicator if still showing
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      debugPrint('Error opening WhatsApp: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error opening WhatsApp: $e')));
      }
    }
  }

  // Helper function to convert hex color string to Color
  // Color _hexToColor(String hexColor) {
  //   hexColor = hexColor.replaceAll('#', '');
  //   if (hexColor.length == 6) {
  //     hexColor = 'FF$hexColor';
  //   }
  //   return Color(int.parse(hexColor, radix: 16));
  // }

  // Open Instagram profile
  void _openInstagram(String username) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      // Clean the username (remove @ if present)
      final cleanUsername =
          username.startsWith('@') ? username.substring(1) : username;

      // First try to open in Instagram app
      final Uri instagramUri = Uri.parse(
        'instagram://user?username=$cleanUsername',
      );
      bool launched = await launchUrl(
        instagramUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        // If Instagram app isn't installed, open in browser
        final Uri webUri = Uri.parse(
          'https://www.instagram.com/$cleanUsername/',
        );
        launched = await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );

        if (!launched && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open Instagram profile')),
          );
        }
      }

      // Remove loading indicator
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Remove loading indicator if still showing
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      debugPrint('Error opening Instagram: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error opening Instagram: $e')));
      }
    }
  }
}
