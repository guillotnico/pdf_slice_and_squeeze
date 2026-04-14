import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/constants/app_constants.dart';
import 'package:pdf_slicer/core/theme/app_theme.dart';

/// Displays a single PDF page thumbnail. Shows a numbered badge when selected.
class PageCard extends StatelessWidget {
  final int pageNumber;
  final String thumbnailDataUrl;
  final bool isSelected;

  /// 1-based position within the current selection order. Only meaningful when
  /// [isSelected] is true.
  final int selectionOrder;

  final VoidCallback onTap;

  const PageCard({
    super.key,
    required this.pageNumber,
    required this.thumbnailDataUrl,
    required this.isSelected,
    required this.selectionOrder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animationFast,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withValues(alpha: 0.08)
              : AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.15),
                    blurRadius: 20,
                  ),
                ]
              : const [],
        ),
        padding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            _buildContent(),
            if (isSelected) _buildBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Opacity(
              opacity: isSelected ? 1.0 : 0.7,
              child: Image.network(
                thumbnailDataUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image, color: AppColors.textMuted),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$pageNumber',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            color: isSelected ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge() {
    return Positioned(
      top: 0,
      right: 0,
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '$selectionOrder',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
