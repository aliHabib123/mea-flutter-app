import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:signature/signature.dart';
import 'package:mea_mobile/widgets/custom_dropdown.dart';
import 'package:mea_mobile/services/api/api_service.dart';
import 'package:dio/dio.dart';
import 'package:mea_mobile/utils/app_assets.dart';
import 'package:mea_mobile/constants/app_constants.dart';

class ForceProfileUpdatePanel extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  const ForceProfileUpdatePanel({Key? key, this.initialData}) : super(key: key);

  @override
  State<ForceProfileUpdatePanel> createState() =>
      _ForceProfileUpdatePanelState();
}

class _ForceProfileUpdatePanelState extends State<ForceProfileUpdatePanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _staffNumberController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  String? _selectedGender;
  String? _selectedBloodType;
  String? _selectedUserType;
  File? _profilePictureFile;
  Uint8List? _signatureImage;
  bool _isLoading = false;
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    if (data != null) {
      _nameController.text = data['name'] ?? '';
      _emailController.text = data['email'] ?? '';
      _mobileController.text = data['mobile'] ?? '';
      _addressController.text = data['address'] ?? '';
      _staffNumberController.text = data['staff_number'] ?? '';
      _selectedGender = data['gender'];
      _selectedBloodType = data['blood_type'];
      _selectedUserType = data['user_type'] ?? data['user_type_string'];
    }
  }

  Future<void> _pickProfilePicture() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _profilePictureFile = File(image.path));
    }
  }

  Future<void> _pickSignature() async {
    _signatureController.clear();
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Draw Signature'),
            content: SizedBox(
              width: 300,
              height: 150,
              child: Signature(
                controller: _signatureController,
                backgroundColor: Colors.grey[200]!,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  if (_signatureController.isNotEmpty) {
                    final signature = await _signatureController.toPngBytes();
                    setState(() => _signatureImage = signature);
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please draw your signature.'),
                      ),
                    );
                  }
                },
                child: const Text('Save'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final apiService = ApiService();
      final fields = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'address': _addressController.text.trim(),
        'gender': _selectedGender,
        'blood_type': _selectedBloodType,
        'user_type': _selectedUserType,
        'staff_number': _staffNumberController.text.trim(),
      };
      // Build FormData for multipart upload
      FormData formData = FormData.fromMap({
        ...fields,
        if (_profilePictureFile != null)
          'profile_picture': await MultipartFile.fromFile(
            _profilePictureFile!.path,
          ),
        if (_signatureImage != null)
          'signature': MultipartFile.fromBytes(
            _signatureImage!,
            filename: 'signature.png',
          ),
      });

      final response = await apiService.put(
        '/api/user/profile',
        data: formData,
      );
      if (response['success'] == true) {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Profile update failed'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image and overlay
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(AppAssets.signupBackground),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(color: Colors.black.withAlpha(100)),
        ),
        // Main content with transparent Scaffold
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Text(''),
            automaticallyImplyLeading: false,
          ),
          body: AbsorbPointer(
            absorbing: _isLoading,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Update Your Profile',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _nameController,
                              'Full Name',
                              true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _staffNumberController,
                              'Staff Number',
                              false,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _emailController,
                              'Email',
                              true,
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _mobileController,
                              'Mobile',
                              false,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      _buildTextField(_addressController, 'Address', false),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDropdownField(
                              'Gender',
                              genderOptions,
                              _selectedGender,
                              (val) => setState(() => _selectedGender = val),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDropdownField(
                              'Blood Type',
                              bloodTypesOptions,
                              _selectedBloodType,
                              (val) => setState(() => _selectedBloodType = val),
                            ),
                          ),
                        ],
                      ),
                      _buildDropdownField(
                        'Title',
                        cabinCrewTitleOptions,
                        _selectedUserType,
                        (val) => setState(() => _selectedUserType = val),
                      ),
                      _buildPasswordField(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _pickProfilePicture,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppTheme.meaBlue,
                                foregroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                              ),
                              child: Text(
                                _profilePictureFile != null
                                    ? 'Change Picture'
                                    : 'Add Picture',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _pickSignature,
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppTheme.meaBlue,
                                foregroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                              ),
                              child: Text(
                                _signatureImage != null
                                    ? 'Change Signature'
                                    : 'Add Signature',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 50),
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaRed,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child:
                            _isLoading
                                ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Text('SAVE CHANGES'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    bool isRequired, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
            hintStyle: const TextStyle(color: Colors.white70, fontSize: 11),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 6,
              horizontal: 10,
            ),
          ),
          validator: (value) {
            if (isRequired && (value == null || value.trim().isEmpty)) {
              return '$label is required.';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    List<Map<String, String>> options,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: CustomDropdown<Map<String, String>>(
        hint: label,
        value:
            value == null
                ? null
                : options.firstWhere(
                  (opt) => opt['value'] == value,
                  orElse: () => options[0],
                ),
        items: options,
        onChanged: (selected) => onChanged(selected?['value']),
        itemAsString: (item) => item['display'] ?? '',
        isRequired: label == 'Gender' || label == 'Title',
        hasError: false,
      ),
    );
  }

  Widget _buildPasswordField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        decoration: BoxDecoration(color: Colors.black.withAlpha(128)),
        child: TextFormField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: InputDecoration(
            labelText: 'Password',
            labelStyle: const TextStyle(color: Colors.white, fontSize: 11),
            hintStyle: const TextStyle(color: Colors.white70, fontSize: 11),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 6,
              horizontal: 10,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: Colors.white70,
                size: 18,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required.';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters.';
            }
            return null;
          },
        ),
      ),
    );
  }
}
