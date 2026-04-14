import 'dart:js_interop';

// ---------------------------------------------------------------------------
// JS function bindings (defined in web/index.html)
// ---------------------------------------------------------------------------

/// Calls pdf.js to render every page of a PDF as JPEG data-URL thumbnails.
/// Expects a Uint8Array of the raw PDF bytes.
/// Returns a JS object: { count: number, thumbnails: string[] }
@JS('renderPdfThumbnails')
external JSPromise<JSObject> jsRenderThumbnails(JSUint8Array bytes);

/// Calls pdf-lib to copy selected pages (0-based indices) into a new PDF.
/// Returns the new PDF as a Uint8Array.
@JS('extractPdfPages')
external JSPromise<JSAny> jsExtractPages(
  JSUint8Array bytes,
  JSArray<JSNumber> pageIndices,
);

/// Creates an invisible <a> element with [download] attribute to trigger
/// a browser-native file download.
@JS('triggerDownload')
external void jsTriggerDownload(JSAny bytes, JSString filename);

// ---------------------------------------------------------------------------
// Extension type to read the thumbnail result object from JS.
// ---------------------------------------------------------------------------

extension type ThumbnailResult._(JSObject _) implements JSObject {
  external JSNumber get count;
  external JSArray<JSString> get thumbnails;
}
