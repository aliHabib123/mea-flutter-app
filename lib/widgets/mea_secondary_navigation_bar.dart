import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/screens/search_results_screen.dart';
import 'package:mea_mobile/theme/app_theme.dart';

/// A secondary navigation bar that appears below the main top navigation bar.
///
/// This bar contains a search field and a burger menu icon that opens a drawer.
/// On the home screen, the search field is always open. On internal pages,
/// it shows a title and a search icon that can be tapped to open the search field.
class MEASecondaryNavigationBar extends StatefulWidget {
  final bool useSecondaryTheme;

  /// The title to display on internal pages. If null, the search field will be shown.
  final String? title;

  /// Whether this is being displayed on the home screen.
  final bool isHomeScreen;

  /// Callback when the burger menu is tapped.
  final VoidCallback onMenuTap;

  /// Callback when the search field is submitted.
  final Function(String)? onSearch;

  /// Custom icon widget to use for the menu button.
  /// If provided, this will be used instead of the default menu icon.
  final Widget? menuIcon;

  const MEASecondaryNavigationBar({
    this.useSecondaryTheme = false,
    super.key,
    this.title,
    this.isHomeScreen = false,
    required this.onMenuTap,
    this.onSearch,
    this.menuIcon,
  });

  @override
  State<MEASecondaryNavigationBar> createState() =>
      _MEASecondaryNavigationBarState();
}

class _MEASecondaryNavigationBarState extends State<MEASecondaryNavigationBar> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // If on home screen, search is always visible
    _isSearching = widget.isHomeScreen;
  }

  @override
  void didUpdateWidget(MEASecondaryNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isHomeScreen != widget.isHomeScreen) {
      setState(() {
        _isSearching = widget.isHomeScreen;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
      }
    });
  }

  void _handleSearch(String value) {
    // Don't search if query is empty or too short
    if (value.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter at least 2 characters to search',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppTheme.meaRed,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    
    // Clear the search field
    _searchController.clear();
    
    // If onSearch callback is provided, use it (for backward compatibility)
    if (widget.onSearch != null) {
      widget.onSearch!(value);
      return;
    }
    
    // Otherwise, navigate to the search results screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SearchResultsScreen(searchQuery: value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: widget.useSecondaryTheme ? AppTheme.meaRed : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              red: 0,
              green: 0,
              blue: 0,
              alpha: 0.3,
            ),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          children: [
            // Left side - Search or Title
            Expanded(
              child:
                  _isSearching || widget.isHomeScreen
                      ? _buildSearchField()
                      : _buildTitle(),
            ),
            // Right side - Search icon or Menu icon
            _isSearching && !widget.isHomeScreen
                ? Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.only(top: 4.0),
                  alignment: Alignment.center,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 32),
                    onPressed: _toggleSearch,
                    color:
                        widget.useSecondaryTheme
                            ? Colors.white
                            : AppTheme.meaGreen,
                    iconSize: 32,
                    padding: EdgeInsets.zero,
                  ),
                )
                : !_isSearching && !widget.isHomeScreen
                ? Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.only(top: 4.0),
                  alignment: Alignment.center,
                  child: IconButton(
                    icon: const Icon(Icons.search, size: 32),
                    onPressed: _toggleSearch,
                    color:
                        widget.useSecondaryTheme
                            ? Colors.white
                            : AppTheme.meaGreen,
                    iconSize: 32,
                    padding: EdgeInsets.zero,
                  ),
                )
                : const SizedBox(width: 8),
            // Menu icon (animated or static)
            widget.menuIcon != null
                ? Container(
                  alignment: Alignment.center,
                  child: IconButton(
                    icon: widget.menuIcon!,
                    onPressed: widget.onMenuTap,
                    color:
                        widget.useSecondaryTheme
                            ? Colors.white
                            : AppTheme.meaRed,
                    padding: EdgeInsets.zero,
                  ),
                )
                : Container(
                  alignment: Alignment.center,
                  child: IconButton(
                    icon: const Icon(Icons.menu, size: 32),
                    onPressed: widget.onMenuTap,
                    color:
                        widget.useSecondaryTheme
                            ? Colors.white
                            : AppTheme.meaRed,
                    iconSize: 32,
                    padding: EdgeInsets.zero,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 35,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black, width: 1.0),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, color: AppTheme.meaGreen, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: Center(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'SEARCH IN HERE',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  isDense: true,
                  isCollapsed: true,
                ),
                textAlignVertical: TextAlignVertical.center,
                style: GoogleFonts.poppins(fontSize: 14),
                textInputAction: TextInputAction.search,
                onSubmitted: _handleSearch,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: Text(
        widget.title ?? 'SPECIAL OFFERS',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w500, // Medium weight
          color: widget.useSecondaryTheme ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}
