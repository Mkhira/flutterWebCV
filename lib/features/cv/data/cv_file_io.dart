// Public entry point for file IO. The web implementation triggers a real
// download via a Blob + anchor click (matching the HTML version's UX); the
// non-web fallback copies the payload to the clipboard. Conditional imports
// keep web-only types out of the mobile build.
export 'cv_file_io_io.dart'
    if (dart.library.js_interop) 'cv_file_io_web.dart';
