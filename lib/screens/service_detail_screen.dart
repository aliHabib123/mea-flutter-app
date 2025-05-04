import 'package:flutter/material.dart';
import 'package:mea_mobile/models/service_model.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/services/auth/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';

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

  @override
  void initState() {
    super.initState();
    // Check if text is likely to need a read more button
    // This is a simple heuristic - if the text is longer than 300 characters
    // or has more than 5 lines, show the read more button
    if (widget.service.text.length > 300 ||
        widget.service.text.split('\n').length > _maxLines) {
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
        title: Text(widget.service.title),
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
                      widget.service.imageUrl.isNotEmpty
                          ? Image.network(
                            widget.service.imageUrl,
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
                    if (index < widget.service.rating.floor()) {
                      icon = Icons.star;
                    } else if (index < widget.service.rating) {
                      icon = Icons.star_half;
                    } else {
                      icon = Icons.star_border;
                    }
                    return Icon(icon, color: Colors.amber, size: 34);
                  }),
                  const SizedBox(width: 8),
                  Text(
                    widget.service.rating.toString(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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
                    widget.service.title,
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
                          text: widget.service.companyName,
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
                          text: widget.service.companyLocation,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Company phone
                  if (widget.service.companyPhone.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: GestureDetector(
                        onTap: () => _openWhatsApp(widget.service.companyPhone),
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
                                text: widget.service.companyPhone,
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

                  // Service text with read more functionality
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.service.text,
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
                  ),

                  const SizedBox(height: 16),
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
                        onPressed:
                            () => _openWhatsApp(widget.service.companyPhone),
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

  void _openWhatsApp(String phoneNumber) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid phone number'))
        );
        return;
      }
      
      // Create custom message with user information
      String message = "Hi, I saw your Service on the Lebanese Cabin Crew Association App, I want to book please.\n\n";
      message += "Here are my Info:\n";
      message += "Full Name: ${currentUser?.name ?? 'Not provided'}\n";
      message += "Staff Number: ${currentUser?.staffNumber ?? 'Not provided'}\n\n";
      message += "Service: ${widget.service.title}\n";
      message += "Company: ${widget.service.companyName}\n";
      
      // Create WhatsApp URL with the custom message
      final encodedMessage = Uri.encodeComponent(message);
      final Uri whatsappUri = Uri.parse('https://wa.me/$cleanPhone?text=$encodedMessage');
      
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening WhatsApp: $e'))
        );
      }
    }
  }
}
