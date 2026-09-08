import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/design_tokens.dart';
import '../../features/cv/domain/cv_data.dart';

/// Row of small circular icon buttons for the contact channels present in
/// [PersonalInfo]. Empty channels are simply skipped.
class SocialLinks extends StatelessWidget {
  const SocialLinks({
    super.key,
    required this.personal,
    this.size = 40,
    this.alignment = WrapAlignment.start,
  });

  final PersonalInfo personal;
  final double size;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final entries = <(IconData, String, String)>[
      if (personal.github.isNotEmpty)
        (Icons.code_rounded, 'GitHub', personal.github),
      if (personal.linkedin.isNotEmpty)
        (Icons.work_outline_rounded, 'LinkedIn', personal.linkedin),
      if (personal.portfolio.isNotEmpty)
        (Icons.language_rounded, 'Portfolio', personal.portfolio),
      if (personal.email.isNotEmpty)
        (Icons.alternate_email_rounded, 'Email', 'mailto:${personal.email}'),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: alignment,
      children: [
        for (final (icon, label, url) in entries)
          _SocialButton(icon: icon, label: label, url: url, size: size),
      ],
    );
  }
}

class _SocialButton extends StatefulWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.url,
    required this.size,
  });

  final IconData icon;
  final String label;
  final String url;
  final double size;

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _hovered = false;
  bool _focused = false;

  Future<void> _open() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final lifted = _hovered || _focused;
    return Tooltip(
      message: widget.label,
      child: Semantics(
        button: true,
        link: true,
        label: '${widget.label}, opens in new tab',
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowHoverHighlight: (h) => setState(() => _hovered = h),
          onShowFocusHighlight: (f) => setState(() => _focused = f),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _open();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: _open,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: lifted ? palette.accent : palette.glass,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _focused
                      ? palette.ink
                      : (lifted ? palette.accent : palette.borderHi),
                  width: _focused ? 2 : 1,
                ),
                boxShadow: lifted ? palette.hoverAmbient : const [],
              ),
              child: Icon(
                widget.icon,
                size: widget.size * 0.45,
                color: lifted ? palette.onAccent : palette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
