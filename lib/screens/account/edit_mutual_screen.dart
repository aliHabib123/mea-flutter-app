import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mea_mobile/screens/account/my_mutuals_screen.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/flushbar_utils.dart';

class EditMutualScreen extends StatefulWidget {
  final MutualItem mutual;
  final int mutualId;

  const EditMutualScreen({
    super.key,
    required this.mutual,
    required this.mutualId,
  });

  @override
  State<EditMutualScreen> createState() => _EditMutualScreenState();
}

class _EditMutualScreenState extends State<EditMutualScreen> {
  bool _removedInitialImage = false;
  final _formKey = GlobalKey<FormState>();
  late DateTime? _flightDate;
  late TimeOfDay? _flightTime;
  late TextEditingController _flightNumberController;
  late TextEditingController _descriptionController;
  File? _imageFile;
  bool _isLoading = false;
  bool _canEdit = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // Initialize controllers with existing data
    _flightNumberController = TextEditingController(
      text: widget.mutual.flightNo,
    );
    _descriptionController = TextEditingController(
      text: widget.mutual.description,
    );

    // Parse flight date
    try {
      if (widget.mutual.date.isNotEmpty) {
        // Parse date in dd/MM/yyyy format
        final dateComponents = widget.mutual.date.split('/');
        if (dateComponents.length == 3) {
          final day = int.parse(dateComponents[0]);
          final month = int.parse(dateComponents[1]);
          final year = int.parse(dateComponents[2]);
          _flightDate = DateTime(year, month, day);
        }
      }
    } catch (e) {
      debugPrint('Error parsing date: $e');
      _flightDate = null;
    }

    // Parse flight time
    if (widget.mutual.time.isNotEmpty) {
      final timeComponents = widget.mutual.time.split(':');
      if (timeComponents.length == 2) {
        try {
          final hour = int.parse(timeComponents[0]);
          final minute = int.parse(timeComponents[1]);
          _flightTime = TimeOfDay(hour: hour, minute: minute);
        } catch (e) {
          debugPrint('Error parsing time: $e');
          _flightTime = null;
        }
      }
    } else {
      _flightTime = null;
    }

    // Check if the flight date and time have passed
    _checkIfCanEdit();
  }

  void _checkIfCanEdit() {
    if (_flightDate != null) {
      final now = DateTime.now();

      // Create a datetime combining flight date and time
      final flightDateTime = DateTime(
        _flightDate!.year,
        _flightDate!.month,
        _flightDate!.day,
        _flightTime?.hour ?? 0,
        _flightTime?.minute ?? 0,
      );

      // Can only edit if the flight is in the future
      setState(() {
        _canEdit = flightDateTime.isAfter(now);
      });
    }
  }

  Future<void> _pickImage() async {
    if (!_canEdit) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _updateMutual() async {
    if (!_formKey.currentState!.validate() ||
        _flightDate == null ||
        _flightTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();

      final dateStr = DateFormat('yyyy-MM-dd').format(_flightDate!);
      final timeStr =
          '${_flightTime!.hour.toString().padLeft(2, '0')}:${_flightTime!.minute.toString().padLeft(2, '0')}';

      final fields = {
        'flight_date': dateStr,
        'flight_time': timeStr,
        'flight_number': _flightNumberController.text.trim(),
        'description': _descriptionController.text.trim(),
      };

      Map<String, Uint8List>? files;
      // If image is removed and no new image picked, send image as empty string
      if (_imageFile == null && _removedInitialImage) {
        fields['image'] = '';
        fields['remove_image'] = 'true';
        files = null;
      } else if (_imageFile != null) {
        files = {'image': await _imageFile!.readAsBytes()};
      }

      // Use postMultipart with PUT method for file uploads
      await apiService.postMultipart(
        '/api/mutuals/${widget.mutualId}',
        fields: fields,
        files: files,
      );

      if (!mounted) return;

      // Show success message and wait for it to complete before navigating
      await showSuccessFlushbar(context, 'Mutual updated successfully!');
      // Return to previous screen with true to indicate update
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      // Show error message using the utility function and wait for it to complete
      if (mounted) {
        await showErrorFlushbar(context, 'Failed to update mutual: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMutual() async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Delete Mutual'),
                content: const Text(
                  'Are you sure you want to delete this mutual? This action cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('CANCEL'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('DELETE'),
                  ),
                ],
              ),
        ) ??
        false;

    if (!confirmed) return;

    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();
      await apiService.delete('/api/mutuals/${widget.mutualId}');

      if (!mounted) return;

      // Return to the previous screen immediately with true to indicate deletion
      Navigator.of(context).pop(true);
    } catch (e) {
      // Show error message using the utility function
      if (!mounted) return;
      showErrorFlushbar(context, 'Failed to delete mutual: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _flightNumberController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mutual'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          if (_canEdit)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteMutual,
              tooltip: 'Delete Mutual',
            ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_canEdit)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.shade700),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.amber,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'This mutual cannot be edited because the flight date has already passed.',
                                style: TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Flight Date
                    Text(
                      'Flight Date *',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap:
                          _canEdit
                              ? () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _flightDate ?? DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                );
                                if (picked != null) {
                                  setState(() => _flightDate = picked);
                                  _checkIfCanEdit();
                                }
                              }
                              : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _flightDate != null
                                  ? DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(_flightDate!)
                                  : 'Select Date',
                              style: TextStyle(
                                color:
                                    _flightDate != null
                                        ? Colors.black
                                        : Colors.grey,
                              ),
                            ),
                            Icon(
                              Icons.calendar_today,
                              color:
                                  _canEdit ? Colors.grey : Colors.grey.shade300,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Flight Time
                    Text(
                      'Flight Time *',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap:
                          _canEdit
                              ? () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: _flightTime ?? TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setState(() => _flightTime = picked);
                                  _checkIfCanEdit();
                                }
                              }
                              : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _flightTime != null
                                  ? '${_flightTime!.hour.toString().padLeft(2, '0')}:${_flightTime!.minute.toString().padLeft(2, '0')}'
                                  : 'Select Time',
                              style: TextStyle(
                                color:
                                    _flightTime != null
                                        ? Colors.black
                                        : Colors.grey,
                              ),
                            ),
                            Icon(
                              Icons.access_time,
                              color:
                                  _canEdit ? Colors.grey : Colors.grey.shade300,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Flight Number
                    Text(
                      'Flight Number *',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _flightNumberController,
                      enabled: _canEdit,
                      decoration: InputDecoration(
                        hintText: 'e.g. ME307',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Flight number is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'Description *',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: _canEdit,
                      // Removed maxLines: 4 to make it a single-line input
                      decoration: InputDecoration(
                        hintText: 'Enter description',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Description is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Image Upload
                    Text(
                      'Image (Optional)',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _canEdit ? _pickImage : null,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_imageFile != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 100,
                                  width: double.infinity,
                                  child: Image.file(
                                    _imageFile!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 100,
                                  ),
                                ),
                              )
                            else if ((widget.mutual.thumbnailUrl != null || widget.mutual.imageUrl != null) &&
                                !_removedInitialImage)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox(
                                  height: 100,
                                  width: double.infinity,
                                  child: Image.network(
                                    widget.mutual.thumbnailUrl ?? widget.mutual.imageUrl!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 100,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.image,
                                              color:
                                                  _canEdit
                                                      ? Colors.grey
                                                      : Colors.grey.shade300,
                                              size: 40,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Tap to select image',
                                              style: TextStyle(
                                                color:
                                                    _canEdit
                                                        ? Colors.grey
                                                        : Colors.grey.shade300,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              )
                            else
                              Expanded(
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.image,
                                        color:
                                            _canEdit
                                                ? Colors.grey
                                                : Colors.grey.shade300,
                                        size: 40,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tap to select image',
                                        style: TextStyle(
                                          color:
                                              _canEdit
                                                  ? Colors.grey
                                                  : Colors.grey.shade300,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if ((_imageFile != null ||
                                    (widget.mutual.imageUrl != null &&
                                        !_removedInitialImage)) &&
                                _canEdit)
                              const SizedBox(height: 8),
                            if ((_imageFile != null ||
                                    (widget.mutual.imageUrl != null &&
                                        !_removedInitialImage)) &&
                                _canEdit)
                              Padding(
                                padding: const EdgeInsets.only(top: 0.0),
                                child: TextButton.icon(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'Remove Image',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  onPressed:
                                      () => setState(() {
                                        if (_imageFile != null) {
                                          _imageFile = null;
                                        } else if (widget.mutual.imageUrl !=
                                                null &&
                                            !_removedInitialImage) {
                                          _removedInitialImage = true;
                                        }
                                      }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _canEdit ? _updateMutual : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          disabledBackgroundColor: Colors.grey.shade300,
                        ),
                        child: Text(
                          'UPDATE MUTUAL',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Color.fromRGBO(0, 0, 0, 0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
