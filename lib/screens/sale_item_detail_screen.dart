import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/sale_item_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/blue_info_banner.dart';
import 'package:url_launcher/url_launcher.dart';

class SaleItemDetailScreen extends StatefulWidget {
  final SaleItemModel item;

  const SaleItemDetailScreen({
    super.key,
    required this.item,
  });

  @override
  State<SaleItemDetailScreen> createState() => _SaleItemDetailScreenState();
}

class _SaleItemDetailScreenState extends State<SaleItemDetailScreen> {
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final whatsappUrl = "https://wa.me/$phoneNumber";
    final uri = Uri.parse(whatsappUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch WhatsApp'),
        ),
      );
    }
  }

  Future<void> _launchEmail(String email) async {
    final emailUrl = "mailto:$email";
    final uri = Uri.parse(emailUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch email app'),
        ),
      );
    }
  }

  Future<void> _launchPhone(String phoneNumber) async {
    final phoneUrl = "tel:$phoneNumber";
    final uri = Uri.parse(phoneUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not launch phone app'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image carousel
            if (item.imageUrls.isNotEmpty)
              Stack(
                children: [
                  // Main image
                  Container(
                    height: 300,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                    ),
                    child: PageView.builder(
                      itemCount: item.imageUrls.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentImageIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Image.network(
                          item.imageUrls[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.error_outline,
                                size: 50,
                                color: Colors.grey,
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                      
                  // Page indicator
                  if (item.imageUrls.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          item.imageUrls.length,
                          (index) => Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _currentImageIndex == index
                                  ? AppTheme.meaRed
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                  
                  // Featured badge
                  if (item.isFeatured)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.meaRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'FEATURED',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            
            // Item details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price (moved above title and made red)
                  Text(
                    '\$${item.price}',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.meaRed,
                    ),
                  ),
                  
                  const SizedBox(height: 4),
                  
                  // Title (decreased font size)
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      fontSize: 20, // Decreased from 24
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                      
                  const SizedBox(height: 16),
                  
                  // Removed 'Description' heading as requested
                  const SizedBox(height: 8),
                  Text(
                    item.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Location removed as requested
                  
                  const SizedBox(height: 32),
                  
                  // Contact section
                  Text(
                    'Contact Seller',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.meaRed,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Buttons side by side
                  Row(
                    children: [
                      // WhatsApp button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _launchWhatsApp(item.contactPhone),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366), // WhatsApp green
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: Image.asset(
                            'assets/icons/whatsapp.png',
                            width: 20,
                            height: 20,
                          ),
                          label: Text(
                            'WhatsApp',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Call button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _launchPhone(item.contactPhone),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.meaBlue,
                            side: const BorderSide(color: AppTheme.meaBlue),
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.phone, size: 18),
                          label: Text(
                            'Call',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Email button removed as requested
                ],
              ),
            ),
            
            // Loyalty banner at the bottom
            const BlueInfoBanner(
              type: BannerType.loyalty,
              loyaltyPoints: 0,
            ),
            
            // Bottom padding to avoid overlap with navigation bar
            const SizedBox(height: 90),
          ],
        ),
      ),
    );
  }
}
