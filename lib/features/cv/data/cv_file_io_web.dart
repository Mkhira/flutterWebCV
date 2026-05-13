import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Outcome of [downloadJson]. The UI uses this to surface an appropriate toast.
enum DownloadOutcome { downloaded, copiedToClipboard }

/// Web implementation: encodes [json] as a Blob and triggers a download
/// named [filename] via a programmatically-clicked anchor. Mirrors the HTML
/// version's `export-json` handler (cvWeb.html line 2668).
Future<DownloadOutcome> downloadJson({
  required String json,
  required String filename,
}) async {
  final bytes = utf8.encode(json);
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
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
  return DownloadOutcome.downloaded;
}
