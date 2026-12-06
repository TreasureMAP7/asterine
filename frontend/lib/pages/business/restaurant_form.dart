import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/services/restaurant.dart';
import 'package:image_picker/image_picker.dart';

class BusinessResFormPage extends StatefulWidget {
  final Map<String, dynamic>? restaurant;
  const new({super.key, this.restaurant});

  @override
  State<BusinessResFormPage> createState() => _BusinessResFormPageState();
}

class _BusinessResFormPageState extends State<BusinessResFormPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _deliveryFeeController = TextEditingController();

  XFile? _selectedImage;
  Uint8List? _imageBytes;
  String? _existingImageUrl;

  bool _loading = false;

  bool get _isEditMode => widget.restaurant != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      _fillFormWithData();
    }
  }

  void _fillFormWithData() {
    final resto = widget.restaurant!;
    _nameController.text = resto['name'] ?? '';
    _descriptionController.text = resto['description'] ?? '';
    _addressController.text = resto['address'] ?? '';
    _emailController.text = resto['email'] ?? '';
    _phoneController.text = resto['phone'] ?? '';
    _deliveryFeeController.text = resto['deliveryFee']?.toString() ?? '0';
    _existingImageUrl = resto['imageUrl'];
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
      });
    }
  }

  bool _validateBasic() {
    if (_nameController.text.trim().isEmpty) {
      _showErrorSnackBar("Restaurant name is required");
      return false;
    }
    if (_addressController.text.trim().isEmpty) {
      _showErrorSnackBar("Address is required");
      return false;
    }
    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackBar("Email is required");
      return false;
    }
    if (_phoneController.text.trim().isEmpty) {
      _showErrorSnackBar("Phone number is required");
      return false;
    }
    if (_deliveryFeeController.text.trim().isEmpty) {
      _showErrorSnackBar("Delivery fee is required");
      return false;
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_validateBasic()) return;

    if (!_isEditMode && _selectedImage == null) {
      _showErrorSnackBar("Please upload restaurant image");
      return;
    }

    setState(() => _loading = true);

    try {
      final data = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'address': _addressController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'deliveryFee': _deliveryFeeController.text.trim(),
      };

      if (_isEditMode) {
        await RestaurantService.updateRestaurant(data);
      } else {
        await RestaurantService.createRestaurant(
          data: data,
          image: _selectedImage!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? "Restaurant updated successfully!"
                : "Restaurant created successfully! You are now an owner.",
          ),
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      _showErrorSnackBar(errorMessage);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? "Edit Restaurant" : "Open Your Restaurant"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditMode
                    ? "Update Your Restaurant"
                    : "Create Your Restaurant",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isEditMode
                    ? "Update the details of your restaurant below."
                    : "Fill in the details below to start your business.",
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),

              InkWell(
                onTap: (_isEditMode || _loading) ? null : _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: _isEditMode
                        ? Colors.grey.shade100
                        : Colors.grey.shade50,
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _isEditMode && _existingImageUrl != null
                            ? Image.network(
                                _existingImageUrl!,
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildPlaceholder(),
                              )
                            : (_selectedImage != null && _imageBytes != null)
                            ? Image.memory(
                                _imageBytes!,
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                              )
                            : _buildPlaceholder(),
                      ),
                      if (!_isEditMode &&
                          (_selectedImage != null || _imageBytes != null))
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: _loading
                                ? null
                                : () => setState(() {
                                    _selectedImage = null;
                                    _imageBytes = null;
                                  }),
                          ),
                        ),
                      if (_isEditMode)
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "Image update coming soon",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Restaurant Name *",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Description",
                  hintText: "Tell customers about your restaurant...",
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: "Address *",
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email *",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number *",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _deliveryFeeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Delivery Fee (IDR) *",
                  hintText: "0",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.businessMain,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _loading ? null : _submitForm,
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          _isEditMode ? "Save Changes" : "Create Restaurant",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey.shade400),
        const SizedBox(height: 8),
        Text(
          "Tap to upload restaurant image",
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
