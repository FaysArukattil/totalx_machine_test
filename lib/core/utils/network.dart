import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Checks whether the device has active internet connectivity.
Future<bool> hasInternetConnection() async {
  try {
    final result = await InternetAddress.lookup('dns.google')
        .timeout(const Duration(seconds: 3));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  } catch (_) {
    return false;
  }
}

/// Shows a clear popup when the device has no internet connection.
Future<void> showNoInternetDialog(
  BuildContext context, {
  VoidCallback? onRetry,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: AppColors.error),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'No Internet Connection',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: const Text(
        'Please check your Wi-Fi or mobile data and try again.',
      ),
      actions: [
        if (onRetry != null)
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        TextButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            onRetry?.call();
          },
          child: Text(
            onRetry != null ? 'Retry' : 'OK',
            style: const TextStyle(
              color: AppColors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
