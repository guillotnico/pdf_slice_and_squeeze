import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/theme/app_theme.dart';
import 'package:pdf_slicer/presentation/widgets/ghost_button.dart';

/// Row displaying the current file name, page count, and action buttons.
class Toolbar extends StatelessWidget {
  final String fileName;
  final int pageCount;
  final bool allSelected;
  final VoidCallback onToggleSelectAll;
  final VoidCallback onReset;

  const Toolbar({
    super.key,
    required this.fileName,
    required this.pageCount,
    required this.allSelected,
    required this.onToggleSelectAll,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // File name chip
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accentDim,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              fileName,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: AppColors.accent,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$pageCount pages',
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
        const Spacer(),
        GhostButton(
          label: allSelected ? 'Deselect all' : 'Select all',
          onTap: onToggleSelectAll,
        ),
        const SizedBox(width: 8),
        GhostButton(label: 'New PDF', onTap: onReset),
      ],
    );
  }
}
