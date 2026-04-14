import 'package:flutter/material.dart';

import 'package:pdf_slicer/core/constants/app_constants.dart';
import 'package:pdf_slicer/core/theme/app_theme.dart';
import 'package:pdf_slicer/presentation/pages/home_page.dart';

/// Root widget of the application. Configures the theme and sets the home page.
class PdfSlicerApp extends StatelessWidget {
  const PdfSlicerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const HomePage(),
    );
  }
}
