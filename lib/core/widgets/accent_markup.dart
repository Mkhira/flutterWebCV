import 'package:flutter/painting.dart';

import '../../features/cv/domain/site_copy.dart';

/// Turns `Let's *build* something.` into a [TextSpan] whose starred runs use
/// [accent] and the rest [plain]. Shared by the About statement and the
/// contact banner so the dashboard's markup rule renders identically.
TextSpan accentMarkupSpan(
  String markup, {
  required TextStyle plain,
  required TextStyle accent,
}) {
  return TextSpan(
    children: [
      for (final seg in parseAccentMarkup(markup))
        TextSpan(text: seg.text, style: seg.accent ? accent : plain),
    ],
  );
}
