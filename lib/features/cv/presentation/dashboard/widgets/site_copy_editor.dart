import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/design_tokens.dart';
import '../../../../../app/theme.dart';
import '../../../bloc/cv_cubit.dart';
import '../../../domain/cv_data.dart';
import 'editable_entry_card.dart';
import 'editor_header.dart';

/// Edits every piece of public-page wording that is not a CV record: hero
/// eyebrow, buttons and meta line, nav labels, the six section headings, the
/// About credibility sentence, experience and project tags, the Background
/// column titles, the contact banner and the footer.
///
/// Fields are addressed by [SiteCopy.field] keys so adding a new string to
/// [SiteCopy] only needs one more `_Field` row here.
class SiteCopyEditor extends StatefulWidget {
  const SiteCopyEditor({super.key});

  @override
  State<SiteCopyEditor> createState() => _SiteCopyEditorState();
}

class _Field {
  const _Field(this.key, this.label, {this.hint, this.maxLines = 1});
  final String key;
  final String label;
  final String? hint;
  final int maxLines;
}

class _Group {
  const _Group(this.title, this.blurb, this.fields);
  final String title;
  final String blurb;
  final List<_Field> fields;
}

const _tokenHint =
    '{year} = current year · {years} = years of experience · {name} = full name';
const _markupHint = 'Wrap words in *asterisks* for the italic accent face';

const _groups = <_Group>[
  _Group('Hero', 'The first screen. Blank a button label to remove it.', [
    _Field('heroEyebrow', 'Availability pill', hint: _tokenHint),
    _Field('heroPrimaryCta', 'Primary button (scrolls to projects)'),
    _Field('heroContactCta', 'Contact button (opens email)'),
    _Field('heroDownloadCta', 'Download button (exports the DOCX)'),
    _Field('heroYearsLabel', 'Years-of-experience meta line', hint: _tokenHint),
    _Field('heroScrollLabel', 'Scroll cue (bottom-left on desktop)'),
  ]),
  _Group('Navigation', 'Top bar and the phone menu sheet.', [
    _Field('navDownloadLabel', 'Download button label'),
    _Field('navMenuLabel', 'Phone menu heading'),
  ]),
  _Group('Experience cards', 'Small tags in the corner of each role.', [
    _Field(
      'experienceCounter',
      'Counter tag',
      hint: '{n} = card number · {total} = number of roles',
    ),
    _Field('experienceCurrentLabel', 'Tag for the role ending in “Present”'),
  ]),
  _Group('Project link chips', 'GitHub, GitLab and pub.dev are named from the URL.', [
    _Field('projectIosLabel', 'App Store chip'),
    _Field('projectAndroidLabel', 'Google Play chip'),
    _Field('projectLinkLabel', 'Any other link'),
  ]),
  _Group('About statement', 'The one-line credibility sentence after the summary.', [
    _Field(
      'aboutStatement',
      'Statement',
      hint: '$_markupHint · $_tokenHint',
      maxLines: 4,
    ),
  ]),
  _Group('Background columns', 'Titles above the education and language cards.', [
    _Field('educationLabel', 'Education column'),
    _Field('languagesLabel', 'Languages column'),
  ]),
  _Group('Contact banner', 'The closing call-to-action card.', [
    _Field('ctaEyebrow', 'Eyebrow line', hint: _tokenHint),
    _Field('ctaTitle', 'Headline', hint: _markupHint),
  ]),
  _Group('Footer', 'Copyright line, optional note and the back-to-top button.', [
    _Field('footerCopyright', 'Copyright line', hint: _tokenHint),
    _Field('footerNote', 'Footer note', hint: _tokenHint),
    _Field('footerTopLabel', 'Back-to-top button'),
  ]),
];

/// Section heading groups: label · title · accent word · trailing.
const _sectionTitles = <String, String>{
  'about': '01 · About',
  'experience': '02 · Experience',
  'skills': '03 · Stack',
  'projects': '04 · Projects',
  'background': '05 · Background',
  'publications': '06 · Publications',
};

const _sectionFields = <_Field>[
  _Field('label', 'Label (also the nav link)'),
  _Field('title', 'Title, sans part'),
  _Field('italicWord', 'Accent word(s), italic serif'),
  _Field('trailing', 'Trailing, sans part'),
];

class _SiteCopyEditorState extends State<SiteCopyEditor> {
  late final Map<String, TextEditingController> _controllers = {
    for (final g in _groups)
      for (final f in g.fields) f.key: TextEditingController(),
    for (final s in SiteCopy.sectionKeys)
      for (final f in _sectionFields) '$s.${f.key}': TextEditingController(),
  };

  bool _seeded = false;

  void _sync(SiteCopy copy) {
    for (final entry in _controllers.entries) {
      final value = copy.field(entry.key);
      if (entry.value.text != value) entry.value.text = value;
    }
  }

  void _emit(String key, String value) {
    final cubit = context.read<CvCubit>();
    cubit.updateSiteCopy(cubit.state.siteCopy.setField(key, value));
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BlocConsumer<CvCubit, CvData>(
      listenWhen: (a, b) => a.siteCopy != b.siteCopy,
      listener: (_, s) => _sync(s.siteCopy),
      buildWhen: (a, b) => a.siteCopy != b.siteCopy,
      builder: (context, state) {
        if (!_seeded) {
          _sync(state.siteCopy);
          _seeded = true;
        }
        final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EditorHeader(
              prefix: 'Site',
              accentWord: 'copy',
              subtitle:
                  'Every heading, button and banner line on the public page.',
              trailing: OutlinedButton.icon(
                onPressed: () =>
                    context.read<CvCubit>().updateSiteCopy(SiteCopy.defaults),
                icon: const Icon(Icons.restart_alt_rounded, size: 14),
                label: Text('Reset wording', style: CvText.mono(context)),
              ),
            ),
            const SizedBox(height: 24),
            for (final g in _groups) ...[
              _GroupCard(
                title: g.title,
                blurb: g.blurb,
                child: _FieldGrid(
                  isWide: isWide,
                  children: [
                    for (final f in g.fields)
                      (
                        full: f.maxLines > 1,
                        child: LabeledField(
                          label: f.label,
                          controller: _controllers[f.key]!,
                          onChanged: (v) => _emit(f.key, v),
                          hint: f.hint,
                          maxLines: f.maxLines,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 12),
              child: Text(
                'SECTION HEADINGS',
                style: CvText.mono(context, color: palette.inkFaint),
              ),
            ),
            for (final s in SiteCopy.sectionKeys) ...[
              _GroupCard(
                title: _sectionTitles[s]!,
                blurb:
                    'Renders as “title” + italic “accent” + “trailing”, e.g. '
                    '“Selected works.”',
                child: _FieldGrid(
                  isWide: isWide,
                  children: [
                    for (final f in _sectionFields)
                      (
                        full: false,
                        child: LabeledField(
                          label: f.label,
                          controller: _controllers['$s.${f.key}']!,
                          onChanged: (v) => _emit('$s.${f.key}', v),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.title,
    required this.blurb,
    required this.child,
  });
  final String title;
  final String blurb;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.bg2,
        borderRadius: BorderRadius.circular(CvRadii.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: CvText.sans(context, size: 18, weight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            blurb,
            style: CvText.sans(context, size: 13, color: palette.inkDim),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Two-up on wide screens, stacked on phones; `full` entries always span.
class _FieldGrid extends StatelessWidget {
  const _FieldGrid({required this.isWide, required this.children});
  final bool isWide;
  final List<({bool full, Widget child})> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final half = (c.maxWidth - 16) / 2;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final item in children)
              SizedBox(
                width: isWide && !item.full ? half : c.maxWidth,
                child: item.child,
              ),
          ],
        );
      },
    );
  }
}
