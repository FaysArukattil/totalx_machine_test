import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/user_model.dart';
import '../../../services/storage_service.dart';

class UserTile extends StatelessWidget {
  const UserTile({
    super.key,
    required this.user,
    this.resolvedImagePath,
    this.storageService,
    this.onEdit,
    this.onDelete,
  });

  final UserModel user;
  final String? resolvedImagePath;
  final StorageService? storageService;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _UserAvatar(
            imagePath: resolvedImagePath ?? user.imagePath,
            storageService: storageService,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Age: ${user.age}',
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (user.phone.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '+91 ${user.phone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: AppColors.textSecondary,
              ),
              onPressed: onEdit,
            ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.error,
              ),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.imagePath,
    this.storageService,
  });

  final String? imagePath;
  final StorageService? storageService;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null || path.isEmpty) {
      return _fallback();
    }

    final directFile = File(path);
    if (directFile.existsSync()) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.background,
        backgroundImage: FileImage(directFile),
      );
    }

    final storage = storageService ?? StorageService();
    return FutureBuilder<File?>(
      future: storage.getImageFile(path),
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file == null) return _fallback();
        return CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.background,
          backgroundImage: FileImage(file),
        );
      },
    );
  }

  Widget _fallback() {
    return const CircleAvatar(
      radius: 28,
      backgroundColor: AppColors.background,
      child: Icon(
        Icons.person,
        size: 28,
        color: AppColors.textSecondary,
      ),
    );
  }
}
