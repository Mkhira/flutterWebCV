import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web delivery: wrap [bytes] in a Blob and click an anchor to trigger the
/// browser download. Mirrors `cv_file_io_web.dart` so the UX matches the
/// existing JSON-export path.
Future<bool> deliverDocx({
  required Uint8List bytes,
  required String filename,
}) async {
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(
      type:
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    ),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body!.append(anchor as web.Node);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
