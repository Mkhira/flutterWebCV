import 'package:flutter/services.dart';

/// Outcome of [downloadJson]. The UI uses this to surface an appropriate toast
/// (e.g. "Downloaded" on web vs. "Copied to clipboard" on mobile).
enum DownloadOutcome { downloaded, copiedToClipboard }

/// Non-web implementation: copies [json] to the system clipboard. The file
/// name is accepted for API parity with the web version but unused — mobile
/// users paste the JSON wherever they want to save it.
Future<DownloadOutcome> downloadJson({
  required String json,
  required String filename,
}) async {
  await Clipboard.setData(ClipboardData(text: json));
  return DownloadOutcome.copiedToClipboard;
}
