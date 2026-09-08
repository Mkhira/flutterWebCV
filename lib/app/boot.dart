// Platform-specific boot hooks. On web this removes the HTML splash once the
// first Flutter frame has rendered; elsewhere it is a no-op.
export 'boot_io.dart' if (dart.library.js_interop) 'boot_web.dart';
