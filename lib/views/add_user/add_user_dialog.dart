import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../controllers/add_user_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/network.dart';
import '../../core/utils/snackbar.dart';
import '../../core/utils/validators.dart';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_text_field.dart';

class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key, this.user});

  final UserModel? user;

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _ageController;
  String? _existingImagePath;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _ageController = TextEditingController(
      text: user != null ? user.age.toString() : '',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AddUserController>().reset();
        _resolveExistingImage();
      }
    });
  }

  Future<void> _resolveExistingImage() async {
    final stored = widget.user?.imagePath;
    if (stored == null || stored.isEmpty) return;
    final file = await StorageService().getImageFile(stored);
    if (file != null && mounted) {
      setState(() => _existingImagePath = file.path);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _showImageSourceSheet() async {
    final controller = context.read<AddUserController>();
    if (controller.isSaving) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text(AppStrings.pickCamera),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text(AppStrings.pickGallery),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null && mounted) {
      await controller.pickImage(source);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final controller = context.read<AddUserController>();
    final success = await controller.saveUser(
      name: _nameController.text,
      phone: _phoneController.text,
      age: int.parse(_ageController.text.trim()),
      existingUser: widget.user,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop(true);
    } else if (controller.error == AppStrings.noInternet) {
      await showNoInternetDialog(context);
    } else {
      showSnackBar(context, AppStrings.somethingWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AddUserController>();
    final textTheme = Theme.of(context).textTheme;
    final previewPath = controller.imagePath ?? _existingImagePath;

    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? AppStrings.editUser : AppStrings.addUser,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isLandscape)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 12, right: 20),
                            child: _AvatarPicker(
                              imagePath: previewPath,
                              onTap: _showImageSourceSheet,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildFields(controller),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      Center(
                        child: _AvatarPicker(
                          imagePath: previewPath,
                          onTap: _showImageSourceSheet,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ..._buildFields(controller),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: controller.isSaving
                              ? null
                              : () => Navigator.of(context).pop(false),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFE0E0E0),
                            foregroundColor: AppColors.textSecondary,
                            minimumSize: const Size(100, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(AppStrings.cancel),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: controller.isSaving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(100, 40),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: controller.isSaving
                              ? const AppLoader(size: 18, color: Colors.white)
                              : const Text(AppStrings.save),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildFields(AddUserController controller) => [
        AppTextField(
          label: AppStrings.name,
          controller: _nameController,
          validator: Validators.name,
          hintText: 'Enter name',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          enabled: !controller.isSaving,
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: AppStrings.phone,
          controller: _phoneController,
          validator: Validators.phone,
          prefixText: '+91',
          hintText: 'Enter 10-digit number',
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          textInputAction: TextInputAction.next,
          enabled: !controller.isSaving,
        ),
        const SizedBox(height: 14),
        AppTextField(
          label: AppStrings.age,
          controller: _ageController,
          validator: Validators.age,
          hintText: 'Enter age (1-120)',
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          textInputAction: TextInputAction.done,
          enabled: !controller.isSaving,
        ),
      ];
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({
    required this.imagePath,
    required this.onTap,
  });

  final String? imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    final hasFile = path != null && File(path).existsSync();

    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: SizedBox(
          width: 84,
          height: 84,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasFile)
                Image.file(File(path), fit: BoxFit.cover)
              else
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF00B4FF), Color(0xFF2563EB)],
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 52,
                    color: Colors.white70,
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 26,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
