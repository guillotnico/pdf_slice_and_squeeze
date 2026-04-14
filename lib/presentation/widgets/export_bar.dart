import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/theme/app_theme.dart';

/// Sticky bottom bar that shows how many pages are selected and provides the
/// export button.
class ExportBar extends StatelessWidget {
  final List<int> sortedSelection;
  final bool isExporting;
  final String exportProgress;
  final VoidCallback onExport;

  const ExportBar({
    super.key,
    required this.sortedSelection,
    required this.isExporting,
    required this.exportProgress,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final count = sortedSelection.length;
    final pagesLabel = count > 1 ? 'pages selected' : 'page selected';

    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Expanded(child: _buildInfo(count, pagesLabel)),
          const SizedBox(width: 16),
          _buildButton(),
        ],
      ),
    );
  }

  Widget _buildInfo(int count, String pagesLabel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13),
            children: [
              TextSpan(
                text: '$count $pagesLabel',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextSpan(
                text: '  — p.${sortedSelection.join(', ')}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (exportProgress.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              exportProgress,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.accent,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildButton() {
    return Material(
      color: isExporting ? AppColors.accentDisabled : AppColors.accent,
      borderRadius: BorderRadius.circular(10),
      elevation: isExporting ? 0 : 4,
      shadowColor: AppColors.accent.withValues(alpha: 0.3),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: isExporting ? null : onExport,
        hoverColor: AppColors.accentHover,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: isExporting ? _buttonExporting() : _buttonIdle(),
        ),
      ),
    );
  }

  Widget _buttonExporting() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
        SizedBox(width: 8),
        Text(
          'Exporting...',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buttonIdle() {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Export PDF',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 8),
        Icon(Icons.download_rounded, size: 18, color: Colors.white),
      ],
    );
  }
}
