import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/constants/app_constants.dart';
import 'package:pdf_slicer/presentation/widgets/page_card.dart';

/// A responsive grid of [PageCard] widgets that adapts its column count to the
/// available width.
class PageGrid extends StatelessWidget {
  final List<String> thumbnails;
  final Set<int> selectedPages;
  final List<int> sortedSelection;
  final ValueChanged<int> onTogglePage;

  const PageGrid({
    super.key,
    required this.thumbnails,
    required this.selectedPages,
    required this.sortedSelection,
    required this.onTogglePage,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / AppConstants.gridItemMinWidth)
            .floor()
            .clamp(AppConstants.gridMinColumns, AppConstants.gridMaxColumns);

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppConstants.gridSpacing,
            crossAxisSpacing: AppConstants.gridSpacing,
            childAspectRatio: AppConstants.gridAspectRatio,
          ),
          itemCount: thumbnails.length,
          itemBuilder: (_, index) {
            final pageNumber = index + 1;
            final isSelected = selectedPages.contains(pageNumber);
            final order =
                isSelected ? sortedSelection.indexOf(pageNumber) + 1 : 0;

            return PageCard(
              pageNumber: pageNumber,
              thumbnailDataUrl: thumbnails[index],
              isSelected: isSelected,
              selectionOrder: order,
              onTap: () => onTogglePage(pageNumber),
            );
          },
        );
      },
    );
  }
}
