import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vecs/core/constants/app_images.dart';
import 'package:vecs/core/data/data_storage.dart';
import 'package:vecs/core/theme/app_colors.dart';
import 'package:vecs/core/widgets/app_image.dart';
import 'package:vecs/features/home/data/models/category_model.dart';
import 'package:vecs/features/home/data/services/category_service.dart';
import 'package:vecs/features/home/data/services/word_service.dart';

class EditCategoryPage extends StatefulWidget {
  final CategoryModel category;

  const EditCategoryPage({super.key, required this.category});

  @override
  State<EditCategoryPage> createState() => _EditCategoryPageState();
}

class _EditCategoryPageState extends State<EditCategoryPage> {
  Uint8List? _selectedImageBytes;
  String? _existingImagePath;
  late TextEditingController _nameEnController;
  late TextEditingController _nameMsController;
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _existingImagePath = widget.category.image;
    _nameEnController = TextEditingController(text: widget.category.nameEn);
    _nameMsController = TextEditingController(text: widget.category.nameMs);
  }

  @override
  void dispose() {
    _nameEnController.dispose();
    _nameMsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _existingImagePath = null;
      });
    }
  }

  Future<void> _onSave() async {
    final nameEn = _nameEnController.text.trim();
    final nameMs = _nameMsController.text.trim();
    if (nameEn.isEmpty && nameMs.isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('category.please_enter_name'.tr()), duration: const Duration(seconds: 3)),
    );
      return;
    }
    String? imagePath = _existingImagePath;
    if (_selectedImageBytes != null) {
      imagePath = await DataStorage.saveImageBytes(_selectedImageBytes!);
    }
    final categories = await CategoryService.loadCategories();
    final idx = categories.indexWhere((c) => c.id == widget.category.id);
    if (idx >= 0) {
      categories[idx] = CategoryModel(
        id: widget.category.id,
        image: imagePath ?? widget.category.image,
        nameEn: nameEn,
        nameMs: nameMs,
      );
      await CategoryService.saveCategories(categories);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('category.category_updated'.tr()), duration: const Duration(seconds: 3)),
      );
      Navigator.pop(context, true);
    }
  }

  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('category.delete_title'.tr()),
        content: Text(
          'category.delete_content'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final categories = await CategoryService.loadCategories();
    final filtered = categories.where((c) => c.id != widget.category.id).toList();
    await CategoryService.saveCategories(filtered);
    await WordService.saveWords(widget.category.id, []);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('category.category_deleted'.tr()), duration: const Duration(seconds: 3)),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(AppImages.background, fit: BoxFit.cover),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        _buildImageUploadArea(),
                        const SizedBox(height: 24),
                        _buildNameInput(
                          controller: _nameEnController,
                          placeholder: 'category.name_en_placeholder'.tr(),
                        ),
                        const SizedBox(height: 16),
                        _buildNameInput(
                          controller: _nameMsController,
                          placeholder: 'category.name_ms_placeholder'.tr(),
                        ),
                        const SizedBox(height: 32),
                        _buildSaveButton(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dividerHandle,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: AppColors.textPrimary,
                size: 24,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(
              'category.edit_title'.tr(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red, size: 28),
            onPressed: _onDelete,
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadArea() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.dividerHandle.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderMedium),
        ),
        child: _selectedImageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  _selectedImageBytes!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : _existingImagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AppImage(
                      path: _existingImagePath!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 200,
                    ),
                  )
                : Center(
                    child: Icon(Icons.add, size: 64, color: AppColors.textPrimary),
                  ),
      ),
    );
  }

  Widget _buildNameInput({
    required TextEditingController controller,
    required String placeholder,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 16),
          prefixIcon: Icon(Icons.edit, color: AppColors.iconMuted, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _onSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.button,
          foregroundColor: AppColors.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          'category.save'.tr(),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
