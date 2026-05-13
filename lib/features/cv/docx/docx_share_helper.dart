import '../domain/cv_data.dart';
import 'cv_docx_service.dart';
import 'docx_share_helper_io.dart'
    if (dart.library.js_interop) 'docx_share_helper_web.dart';

/// Builds the CV DOCX for [cv] and delivers it: a browser download on web,
/// the OS share sheet on iOS / Android / desktop.
Future<bool> shareCvDocx(CvData cv) async {
  const service = CvDocxService();
  final bytes = await service.build(cv);
  final filename = CvDocxService.filenameFor(cv);
  return deliverDocx(bytes: bytes, filename: filename);
}
