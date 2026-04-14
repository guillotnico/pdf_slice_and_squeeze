import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/constants/app_constants.dart';
import 'package:pdf_slicer/data/repositories/pdf_repository_impl.dart';
import 'package:pdf_slicer/domain/repositories/pdf_repository.dart';
import 'package:pdf_slicer/presentation/state/pdf_slicer_state.dart';
import 'package:pdf_slicer/presentation/widgets/app_header.dart';
import 'package:pdf_slicer/presentation/widgets/drop_zone.dart';
import 'package:pdf_slicer/presentation/widgets/error_banner.dart';
import 'package:pdf_slicer/presentation/widgets/export_bar.dart';
import 'package:pdf_slicer/presentation/widgets/page_grid.dart';
import 'package:pdf_slicer/presentation/widgets/toolbar.dart';

/// Root page of the application. Manages a [PdfSlicerState] and rebuilds
/// the widget tree whenever the state changes.
///
/// Accepts an optional [repository] for dependency injection in tests.
class HomePage extends StatefulWidget {
  final PdfRepository? repository;

  const HomePage({super.key, this.repository});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PdfSlicerState _state;

  @override
  void initState() {
    super.initState();
    _state = PdfSlicerState(
      repository: widget.repository ?? PdfRepositoryImpl(),
    );
    _state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    _state.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(),
                if (_state.error != null)
                  ErrorBanner(
                    message: _state.error!,
                    onDismiss: _state.dismissError,
                  ),
                Expanded(
                  child: _state.hasDocument ? _buildWorkspace() : _buildEmpty(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -- Empty state: show drop zone --

  Widget _buildEmpty() {
    return DropZone(
      isLoading: _state.isLoading,
      onTap: _state.pickAndLoad,
    );
  }

  // -- Document loaded: show grid + export --

  Widget _buildWorkspace() {
    final doc = _state.document!;
    return Column(
      children: [
        Toolbar(
          fileName: doc.fileName,
          pageCount: doc.pageCount,
          allSelected: _state.allSelected,
          onToggleSelectAll: _state.toggleSelectAll,
          onReset: _state.reset,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: PageGrid(
            thumbnails: doc.thumbnails,
            selectedPages: _state.selectedPages,
            sortedSelection: _state.sortedSelection,
            onTogglePage: _state.togglePage,
          ),
        ),
        if (_state.hasSelection)
          ExportBar(
            sortedSelection: _state.sortedSelection,
            isExporting: _state.isExporting,
            exportProgress: _state.exportProgress,
            onExport: _state.exportSelectedPages,
          ),
      ],
    );
  }
}
