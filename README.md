# PDF Slicer -- Flutter Web

Extract and combine PDF pages directly in the browser.

## Quick start

```bash
unzip pdf_slicer_flutter.zip
cd pdf_slicer
flutter create . --project-name pdf_slicer --platforms web
flutter run -d chrome
```

Production build:

```bash
flutter build web
# output in build/web/
```

## Architecture

Clean architecture with three layers. Dependencies flow inward: presentation
depends on domain, domain depends on data, nothing depends on presentation.

```
lib/
  main.dart                              Entry point
  app.dart                               MaterialApp root widget

  core/
    constants/app_constants.dart          Dimensions, durations, labels
    theme/app_theme.dart                  AppColors palette + ThemeData

  data/
    js/pdf_interop.dart                  @JS() bindings for pdf.js and pdf-lib
    services/
      file_picker_service.dart           Browser file-input wrapper
      pdf_render_service.dart            Thumbnail rendering via pdf.js
      pdf_export_service.dart            Page extraction via pdf-lib

  domain/
    models/pdf_document.dart             Loaded PDF value object
    repositories/pdf_repository.dart     Orchestrates the three services

  presentation/
    state/pdf_slicer_state.dart          ChangeNotifier holding all UI state
    pages/home_page.dart                 Main screen (connects state to widgets)
    widgets/
      app_header.dart                    Logo + title + subtitle
      drop_zone.dart                     Initial file-pick area
      toolbar.dart                       File chip + select-all + reset
      page_grid.dart                     Responsive grid layout
      page_card.dart                     Single page thumbnail + badge
      export_bar.dart                    Selection summary + export button
      error_banner.dart                  Dismissible error message
      ghost_button.dart                  Reusable secondary button

web/
  index.html                             Loads pdf.js + pdf-lib from CDN
  manifest.json                          PWA manifest
```

## Tech stack

- **Flutter Web** -- UI framework
- **pdf.js** (CDN) -- renders PDF pages as canvas thumbnails
- **pdf-lib** (CDN) -- copies selected pages into a new PDF
- **dart:js_interop** -- type-safe Dart-to-JS bridge
- **package:web** -- modern Dart web APIs (replaces dart:html)
