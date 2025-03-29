import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/utils/app_assets.dart';

class CustomDropdown<T> extends StatefulWidget {
  final String hint;
  final T? value;
  final List<T> items;
  final bool isRequired;
  final bool hasError;
  final Function(T?) onChanged;
  final String Function(T) itemAsString;

  const CustomDropdown({
    Key? key,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.itemAsString,
    this.isRequired = false,
    this.hasError = false,
  }) : super(key: key);

  @override
  State<CustomDropdown<T>> createState() => _CustomDropdownState<T>();
}

class _CustomDropdownState<T> extends State<CustomDropdown<T>> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showDropdownModal(context);
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(128),
          border:
              widget.hasError
                  ? Border.all(color: Colors.red, width: 1.0)
                  : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.value != null
                      ? widget.itemAsString(widget.value as T)
                      : widget.hint,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: widget.value != null ? Colors.white : Colors.white70,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            // Clear button (X) - only shown when a value is selected
            if (widget.value != null)
              InkWell(
                onTap: () {
                  // Pass null to the onChanged callback to clear the value
                  widget.onChanged(null);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            InkWell(
              onTap: () {
                _showDropdownModal(context);
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Image.asset(
                  AppAssets.dropdownArrowIcon,
                  width: 12,
                  height: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDropdownModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Title and close button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select ${widget.hint.replaceAll('*', '')}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.normal,
                        color: Colors.black,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.meaRed,
                            width: 1.0,
                          ),
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppTheme.meaRed,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Divider
              Container(height: 1, color: Colors.black.withOpacity(0.1)),

              // Items list
              Expanded(
                child: ListView.builder(
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    final isSelected = widget.value == item;

                    return InkWell(
                      onTap: () {
                        widget.onChanged(item);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.black.withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.itemAsString(item),
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color:
                                    isSelected
                                        ? AppTheme.meaRed
                                        : Colors.black87,
                                fontWeight:
                                    isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check,
                                color: AppTheme.meaRed,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
