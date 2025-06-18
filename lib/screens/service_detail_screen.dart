import 'package:flutter/material.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:mea_mobile/services/services/service_details_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ServiceDetailScreen extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  bool _isExpanded = false;
  final int _maxLines = 5;
  bool _showReadMore = false;
  final ServiceDetailsService _serviceDetailsService = ServiceDetailsService();
  bool _isSubmittingRating = false;
  late ServiceModel _service;

  @override
  void initState() {
    super.initState();
    // Initialize service model
    _service = widget.service;

    // Check if text is likely to need a read more button
    // This is a simple heuristic - if the text is longer than 300 characters
    // or has more than 5 lines, show the read more button
    if (_service.text.length > 300 ||
        _service.text.split('\n').length > _maxLines) {
      setState(() {
        _showReadMore = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.meaRed,
        foregroundColor: Colors.white,
        title: Text(_service.title),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Go back to the previous screen
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top spacing
            const SizedBox(height: 40),

            // Left-aligned larger circular image
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        red: 0,
                        green: 0,
                        blue: 0,
                        alpha: 0.1,
                      ),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipOval(
                  child:
                      _service.imageUrl.isNotEmpty
                          ? Image.network(
                            _service.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 50,
                                ),
                              );
                            },
                          )
                          : Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 50,
                            ),
                          ),
                ),
              ),
            ),

            // Rating stars (left aligned)
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...List.generate(5, (index) {
                    IconData icon;
                    if (index < _service.rating.floor()) {
                      icon = Icons.star;
                    } else if (index < _service.rating) {
                      icon = Icons.star_half;
                    } else {
                      icon = Icons.star_border;
                    }
                    return GestureDetector(
                      onTap: () => _showRatingDialog(index + 1),
                      child: Icon(icon, color: Colors.amber, size: 34),
                    );
                  }),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      Text(
                        _service.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${_service.ratingsCount})',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  if (_isSubmittingRating)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.meaRed,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Content padding
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service title
                  Text(
                    _service.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Company name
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
                          text: _service.companyName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Company location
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
                          text: _service.companyLocation,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Company phone
                  if (_service.companyPhone.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: GestureDetector(
                        onTap: () => _openWhatsApp(_service.companyPhone),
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
                                text: _service.companyPhone,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Service description
                  _showReadMore
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          Text(
                            _isExpanded
                                ? _service.text
                                : _service.text.split('\n').length > _maxLines
                                ? _service.text
                                    .split('\n')
                                    .take(_maxLines)
                                    .join('\n')
                                : _service.text.length > 300
                                ? '${_service.text.substring(0, 300)}...'
                                : _service.text,
                            style: const TextStyle(fontSize: 14, height: 1.5),
                            maxLines: _isExpanded ? null : _maxLines,
                            overflow:
                                _isExpanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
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
                      )
                      : Container(),

                  const SizedBox(height: 16),
                  // Instagram button - only show if available
                  if (_service.instagram != null &&
                      _service.instagram!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12.0, bottom: 12.0),
                      child: InkWell(
                        onTap: () => _openInstagram(_service.instagram!),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          decoration: BoxDecoration(
                            color: AppTheme.meaBlue,
                            borderRadius: BorderRadius.circular(
                              20,
                            ), // Rounded pill-shaped button
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Instagram icon
                              FaIcon(
                                FontAwesomeIcons.instagram,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              // Text is inside the button
                              Text(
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

                  // Request section title
                  const Text(
                    'Ready to Request?',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Request description
                  const Text(
                    'Contact the service provider directly via WhatsApp to request this service.',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),

                  const SizedBox(height: 16),

                  // Request button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => _openWhatsApp(_service.companyPhone),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRedSecondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'REQUEST SERVICE',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show rating dialog with initial rating value
  Future<void> _showRatingDialog(int initialRating) async {
    // Check if user is authenticated
    final authService = AuthService();
    final UserModel? currentUser = await authService.getCurrentUser();

    if (currentUser == null) {
      if (!mounted) return;
      await showErrorFlushbar(context, 'Please login to rate this service');
      return;
    }

    // Initialize selected rating with the tapped star value
    int selectedRating = initialRating;

    // Show the rating dialog
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Rate ${_service.title}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select your rating:'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 36,
                        ),
                        onPressed: () {
                          setState(() {
                            selectedRating = index + 1;
                          });
                        },
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _submitRating(selectedRating);
                  },
                  child: const Text('SUBMIT'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Submit rating to the API
  Future<void> _submitRating(int rating) async {
    try {
      // Check if user is authenticated
      final authService = AuthService();
      final String? authToken = await authService.getToken();

      if (authToken == null || authToken.isEmpty) {
        if (!mounted) return;
        await showErrorFlushbar(context, 'Please login to rate this service');
        return;
      }

      setState(() {
        _isSubmittingRating = true;
      });

      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      // Submit rating - ApiService will automatically handle authentication
      final response = await _serviceDetailsService.submitServiceRating(
        _service.id,
        rating,
        null, // No need to pass token as ApiService handles this
      );

      // Remove loading indicator
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      // Update service with new rating
      if (response['success'] == true && response['data'] != null) {
        setState(() {
          // Update the service with new rating data
          _service = ServiceModel(
            id: _service.id,
            title: _service.title,
            text: _service.text,
            image: _service.image,
            imageUrl: _service.imageUrl,
            rating: double.parse(response['data']['average_rating'].toString()),
            ratingsCount:
                response['data']['ratings_count'] ?? _service.ratingsCount,
            companyName: _service.companyName,
            companyLocation: _service.companyLocation,
            companyPhone: _service.companyPhone,
            isActive: _service.isActive,
            priority: _service.priority,
            createdAt: _service.createdAt,
            updatedAt: _service.updatedAt,
            categories: _service.categories,
          );
          _isSubmittingRating = false;
        });

        // Show success message
        if (!mounted) return;
        await showSuccessFlushbar(context, 'Rating submitted successfully');
      } else {
        // Show error message
        if (!mounted) return;
        await showErrorFlushbar(
          context,
          'Failed to submit rating: ${response['message']}',
        );
      }
    } catch (e) {
      // Remove loading indicator if still showing
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      setState(() {
        _isSubmittingRating = false;
      });

      debugPrint('Error submitting rating: $e');
      if (!mounted) return;
      await showErrorFlushbar(context, 'Error submitting rating: $e');
    }
  }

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
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid phone number')));
        return;
      }

      // Create custom message with user information
      String message =
          "Hi, I saw your Service on the Lebanese Cabin Crew Association App, I want to book please.\n\n";
      message += "Here are my Info:\n";
      message += "Full Name: ${currentUser?.name ?? 'Not provided'}\n";
      message +=
          "Staff Number: ${currentUser?.staffNumber ?? 'Not provided'}\n\n";
      message += "Service: ${_service.title}\n";
      message += "Company: ${_service.companyName}\n";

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

  void _openInstagram(String instagramHandle) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      // Process Instagram handle
      String instagramUrl = instagramHandle;

      // If it's just a username without the URL, format it correctly
      if (!instagramHandle.startsWith('http')) {
        // Remove @ if present
        final username =
            instagramHandle.startsWith('@')
                ? instagramHandle.substring(1)
                : instagramHandle;

        // Try to open in Instagram app first
        instagramUrl = 'instagram://user?username=$username';

        try {
          if (await launchUrl(Uri.parse(instagramUrl))) {
            // Remove loading indicator
            if (mounted) Navigator.of(context).pop();
            return;
          }
        } catch (e) {
          // If app URL fails, we'll use the web URL below
          debugPrint('Could not open Instagram app: $e');
        }

        // Fall back to web URL
        instagramUrl = 'https://www.instagram.com/$username/';
      }

      // Remove loading indicator
      if (mounted) Navigator.of(context).pop();

      // Launch URL in browser
      final Uri uri = Uri.parse(instagramUrl);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Instagram')),
        );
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
