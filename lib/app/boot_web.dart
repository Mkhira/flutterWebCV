import 'package:web/web.dart' as web;

/// Fades out and removes the `#splash` element declared in `web/index.html`.
void dismissSplash() {
  final el = web.document.getElementById('splash');
  if (el == null) return;
  el.classList.add('hide');
  // Let the CSS opacity transition finish before pulling it from the DOM.
  Future<void>.delayed(const Duration(milliseconds: 400), () => el.remove());
}
