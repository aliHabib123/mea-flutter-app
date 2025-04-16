import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/user_model.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

class MEATopNavigationBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool centerTitle;
  final double elevation;
  final UserModel? user;
  final bool showLogo;
  final bool showNotification;
  final bool showProfilePicture;
  final int notificationCount;

  const MEATopNavigationBar({
    super.key,
    this.title = '',
    this.onBackPressed,
    this.actions,
    this.centerTitle = true,
    this.elevation = 1.0,
    this.user,
    this.showLogo = true,
    this.showNotification = true,
    this.showProfilePicture = true,
    this.notificationCount = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: elevation,
      automaticallyImplyLeading: false,
      toolbarHeight: 80,
      flexibleSpace: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Logo on the left
              if (showLogo)
                Image.asset(
                  AppAssets.logo,
                  width: 90,
                  // height: 90,
                  // fit: BoxFit.contain,
                ),
              const SizedBox(width: 8),

              // Welcome text and user name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Welcome Back,',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      (user?.name ?? 'FULL NAME').toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              // Notification bell with badge
              if (showNotification)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: Image.asset(
                        AppAssets.notificationsIcon,
                        width: 28,
                        height: 28,
                      ),
                      onPressed: () {
                        // Handle notification tap
                      },
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        left: 0,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.meaRed,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            notificationCount > 99
                                ? '99+'
                                : notificationCount.toString(),
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

              // Profile picture
              if (showProfilePicture)
                Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.meaRed.withOpacity(0.1),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: Icon(Icons.person, color: AppTheme.meaRed, size: 24),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
