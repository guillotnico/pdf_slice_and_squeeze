import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/theme/app_theme.dart';

/// Full-area zone where the user can click (or eventually drag-and-drop)
/// a PDF file to load it.
class DropZone extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;

  const DropZone({
    super.key,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, width: 2),
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withValues(alpha: 0.02),
        ),
        child: Center(child: isLoading ? _buildLoading() : _buildIdle()),
      ),
    );
  }

  Widget _buildLoading() {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: AppColors.accent,
            backgroundColor: AppColors.border,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Loading pages...',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildIdle() {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.upload_file_outlined, size: 48, color: AppColors.textMuted),
        SizedBox(height: 20),
        Text(
          'Drop your PDF here',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'or click to browse',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w300,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}
