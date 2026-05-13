# Plan: Convert `docs/cvWeb.html` to a Flutter App (Web + iOS + Android)

## Context

`docs/cvWeb.html` is a 2,715-line single-file CV/portfolio app (public view + password-protected editor dashboard + JSON I/O + html2pdf PDF + localStorage persistence). The owner wants to migrate it to a maintainable Flutter project that targets **Web (primary) + iOS + Android**, while preserving behaviour and the existing JSON data shape so previously exported JSON keeps working.

The current Flutter project is a fresh scaffold (`lib/main.dart` is the default counter). All other folders (android/ios/web/etc.) already exist from `flutter create`.

### Confirmed decisions

| Decision | Choice |
|---|---|
| Platforms | Web + iOS + Android |
| State management | **BLoC / Cubit** (`flutter_bloc`) |
| Animations | **MVP first, polish later** (defer mesh/magnetic/tilt/scroll-stack) |
| Seed data | Keep real data (Mohamed Khaled Khira) ported from `DEFAULT_DATA` |
| Routing | Path-based (`/`, `/dashboard`) via `go_router` + `usePathUrlStrategy()` |
| PDF | Clean ATS-friendly layout via `pdf` + `printing` packages |
| Reorder UX | Drag-and-drop (`ReorderableListView`) |
| Fonts | `google_fonts` (Instrument Serif, Inter Tight, JetBrains Mono) |

---

## Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8

  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  go_router: ^14.2.0
  shared_preferences: ^2.3.0
  crypto: ^3.0.5
  pdf: ^3.11.0
  printing: ^5.13.0
  file_picker: ^8.1.2
  url_launcher: ^6.3.0
  google_fonts: ^6.2.1
```

`flutter_lucide` from the original plan is dropped — use Material icons (the HTML icons map cleanly: `user`, `briefcase`, `folder`, `settings`, `edit`, `download`, `upload`, `arrow-left`, `arrow-right`, `map-pin`, `zap`, `moon`, `sun`, `plus`, `file-text`, `layers`, `languages`, `graduation-cap` — all have Material equivalents). If a specific Lucide style is needed later, add `lucide_icons` then.

---

## Project Structure

```text
lib/
  main.dart                          // bootstraps repos, runs App
  app/
    app.dart                         // MaterialApp.router + BlocProviders
    router.dart                      // GoRouter: /, /dashboard
    theme.dart                       // light/dark ThemeData from HTML tokens
    design_tokens.dart               // colors, radii, spacing, breakpoints

  core/
    widgets/
      glass_card.dart                // BackdropFilter card
      section_header.dart            // "01 About" + title with italic accent
      responsive_container.dart      // max-width container, breakpoint logic
      app_toast.dart                 // ScaffoldMessenger wrapper
      confirm_dialog.dart            // Yes/Cancel modal

  features/
    cv/
      domain/
        cv_data.dart                 // CvData, PersonalInfo, Experience...
      data/
        cv_default_data.dart         // ports DEFAULT_DATA from HTML
        cv_local_repository.dart     // shared_preferences I/O, JSON encode
      bloc/
        cv_cubit.dart                // load/save/edit/import/export/reset
        cv_state.dart
      presentation/
        public/
          public_cv_page.dart
          widgets/
            public_nav.dart          // top nav + theme toggle + PDF btn
            hero_section.dart        // animated reveal (kept for MVP)
            marquee_strip.dart       // simple horizontal scroller (MVP)
            about_section.dart
            experience_section.dart
            skills_section.dart
            projects_section.dart
            archive_section.dart     // education + languages
            cta_section.dart
            public_footer.dart
            edit_fab.dart            // floating Edit button
        dashboard/
          dashboard_page.dart        // sidebar + main, responsive shell
          widgets/
            dashboard_sidebar.dart
            personal_editor.dart
            profile_editor.dart      // summary + quote
            experience_editor.dart
            skills_editor.dart
            projects_editor.dart
            education_editor.dart
            languages_editor.dart
            settings_editor.dart     // password change, JSON, reset
            editable_entry_card.dart // shared list-item shell (delete/visible/drag)

    auth/
      bloc/
        auth_cubit.dart              // unlock state, hashing
      presentation/
        password_dialog.dart

    pdf/
      cv_pdf_service.dart            // builds pw.Document from CvData
      pdf_share_helper.dart          // Printing.sharePdf on mobile, download on web
```

---

## Data Layer (Phase 1)

Port `DEFAULT_DATA` (HTML lines 1907–2014) verbatim into `cv_default_data.dart` (Mohamed Khaled Khira's real CV).

Typed models (`equatable`-based, with `copyWith`, `fromJson`, `toJson`):

- `CvData { personal, summary, quote, experience[], skills[], projects[], education[], languages[], auth }`
- `PersonalInfo { fullName, title, location, phone, email, linkedin, github, portfolio }`
- `ExperienceItem { role, company, location, startDate, endDate, bullets[], visible }`
- `SkillGroup { category, items[], visible }`
- `ProjectItem { name, role, tagline, iosUrl, androidUrl, linkUrl, bullets[], visible }`
- `EducationItem { degree, school, startDate, endDate, visible }`
- `LanguageItem { name, level, visible }`
- `AuthSettings { passwordHash }`

`CvLocalRepository` (uses `shared_preferences`):
- Storage key: **`cv_data_v7`** (matches HTML exactly — exported JSON from HTML can be imported).
- Theme key: **`cv_theme`** (matches HTML).
- Methods: `load()`, `save(CvData)`, `reset()`, `exportJson()`, `importJson(String)` (validates `personal` object + `experience` list, fills defaults for missing fields).

`CvCubit` exposes one `CvLoaded` state holding `CvData`; emits new state on every edit. Persist on every change.

---

## Theme (Phase 2)

`design_tokens.dart` mirrors the HTML CSS variables from lines 16–95:

**Dark** — bg `#0e2233`, bg-2 `#163149`, bg-3 `#1f4163`, ink `#eaf6f9`, accent `#2bd9c4`, accent-2 `#6de6d8`, signal `#ffa570`.
**Light** — bg `#f9f7f7`, bg-2 `#f0eef0`, bg-3 `#dbe2ef`, ink `#112d4e`, accent `#3f72af`, accent-2 `#112d4e`, signal `#c8401f`.

`google_fonts`:
- Display: Instrument Serif (used for italic accent words in titles — `crafts<em>man</em>`, `<em>shipped</em>`)
- Body: Inter Tight
- Mono: JetBrains Mono (section numbers `01..05`, eyebrows, labels)

`ThemeCubit` toggles theme, persists to `cv_theme` key.

---

## Routing

```dart
GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => PublicCvPage()),
    GoRoute(path: '/dashboard', builder: (_, __) => DashboardPage()),
  ],
);
```

Call `usePathUrlStrategy()` in `main.dart` for clean web URLs. Dashboard route checks `AuthCubit.isUnlocked` — if false, redirect to `/` and surface the login dialog from the Edit FAB.

---

## Public View (Phase 3)

Each HTML section maps to a widget. Render visible records only. All copy/data comes from `CvCubit` state, not hardcoded.

| HTML | Flutter widget |
|---|---|
| `<nav class="nav">` (1581) | `PublicNav` |
| `<section class="hero">` (1597) | `HeroSection` (with reveal animation — kept for MVP) |
| `<div class="marquee">` (1624) | `MarqueeStrip` (simple loop) |
| `<section id="about">` (1631) | `AboutSection` (quote + summary + 3 stat bento) |
| `<section id="work">` (1657) | `ExperienceSection` |
| `<section id="stack">` (1670) | `SkillsSection` (bento grid) |
| `<section id="projects">` (1681) | `ProjectsSection` |
| `<section id="archive">` (1692) | `ArchiveSection` (edu + langs) |
| `<section class="cta">` (1712) | `CtaSection` (email + phone via `url_launcher`) |
| `<footer class="footer">` (1724) | `PublicFooter` |
| `<button class="edit-pin">` (1730) | `EditFab` |

Section numbering and italic-accent words are baked into `SectionHeader`.

**MVP animation scope**: hero reveal, marquee scroll. **Deferred to v1.1**: mesh background blobs, magnetic CTA buttons, bento tilt, scroll-based experience stacking, mouse-following gradients.

---

## Dashboard (Phase 4)

`DashboardPage` shell:
- Desktop (`width >= 900`): sidebar (240px) + main scrollable area, matching HTML `<aside class="dash-sidebar">` (1735).
- Mobile: sidebar collapses into a top tab bar / drawer.
- Eight sections matching the HTML `data-tab` values: `personal`, `summary`, `experience`, `skills`, `projects`, `education`, `languages`, `settings`.
- "Back to site" button → `context.go('/')`.

Editor widgets — each emits updates via `CvCubit`:

- **`PersonalEditor`** — 8 text fields matching HTML lines 1758–1765.
- **`ProfileEditor`** — summary `TextField.multiline` + quote `TextField` (quote isn't editable in the HTML but is shown in About, so we expose it).
- **`ExperienceEditor`** / **`SkillsEditor`** / **`ProjectsEditor`** / **`EducationEditor`** / **`LanguagesEditor`** — each uses `ReorderableListView` of `EditableEntryCard`. Card exposes: edit fields, "visible" toggle, delete, drag handle. "Add" button at top.
- **`SettingsEditor`** — password change form (current/new/confirm, min 6), Export JSON, Import JSON, Reset to defaults. Each destructive action uses `ConfirmDialog`.

Bullets are entered as `TextField.multiline`, one bullet per line (matches HTML behaviour).

---

## Auth (Phase 5)

`AuthCubit` holds `isUnlocked: bool`.

1. Tapping `EditFab` opens `PasswordDialog`.
2. SHA-256-hash the entered password using `crypto` package.
3. If `state.auth.passwordHash` is empty, seed it with the hash of `admin123` (first-run behaviour matches HTML).
4. Compare entered hash to stored hash → unlock and `context.go('/dashboard')`, or show "Wrong password" inline error.
5. Password change in Settings: verify current, validate new (min 6 chars, matches confirm), update `auth.passwordHash`, persist.

Document this as **client-side gate only**, not real security.

---

## JSON Import / Export (Phase 6)

- **Export**: serialize `CvData.toJson()` as pretty JSON, filename `cv_data.json`. Web: trigger a download via a `Blob` + anchor click in a small `dart:html`-gated helper. Mobile: `Printing.sharePdf`-style share via `printing` (or use `share_plus` if needed — but `printing` already includes share for any bytes).
- **Import**: `file_picker` to pick `.json`. Parse, validate `personal` is an object and `experience` is a list, run through `CvData.fromJson` with default fallbacks for missing optional fields. Show `ConfirmDialog` before replacing state. On invalid JSON, show toast with the parse error.
- **Reset**: `ConfirmDialog` → reload `defaultCvData`.

---

## PDF (Phase 7)

`CvPdfService.build(CvData cv) → Future<Uint8List>` produces a clean, ATS-friendly A4 resume:

1. Header: name (large, sans), title, single contact line (email · phone · location · linkedin · github · portfolio — omit blanks).
2. Profile (summary).
3. Experience — role, company, location, dates, bullet list. Visible only.
4. Stack — category: comma-joined items. Visible only.
5. Projects — name, tagline, role, bullets, link URLs. Visible only.
6. Education — degree, school, dates. Visible only.
7. Languages — name (level). Visible only.

Filename: `${fullName.replaceAll(RegExp(r"\s+"), "_")}_CV.pdf`.

Delivery via `printing` package — `Printing.layoutPdf` works on all three platforms (browser download on web, share sheet on mobile).

---

## Responsive Behaviour (Phase 8)

```dart
class Breakpoints {
  static const mobile = 640.0;
  static const tablet = 900.0;
  static const desktop = 1200.0;
}
```

- Hero typography scales with width (clamp via `LayoutBuilder`).
- `about-bento`: 3 cols desktop → 1 col under 760.
- `skills-bento`: 5 cols → 3 (≤900) → 2 (≤600).
- Dashboard sidebar collapses to top tab bar under 900.
- All editor forms use single column on mobile, two columns on desktop where it fits.

---

## Critical files to create/modify

**Create:**
- All of `lib/app/`, `lib/core/`, `lib/features/` per the structure above.
- `pubspec.yaml` — add dependencies, register google_fonts config (no asset declaration needed for google_fonts runtime fetch).
- `web/index.html` — set page title, meta description, favicon.

**Modify:**
- `lib/main.dart` — replace counter scaffold with `App()` bootstrap that initializes `CvLocalRepository`, calls `usePathUrlStrategy()`, wraps in `MultiBlocProvider` (CvCubit, ThemeCubit, AuthCubit).

**Reuse / port directly:**
- `docs/cvWeb.html` lines **1907–2014** → `lib/features/cv/data/cv_default_data.dart` (DEFAULT_DATA).
- `docs/cvWeb.html` lines **16–95** → `lib/app/design_tokens.dart` (CSS variables → Dart `Color`s).
- HTML media-query breakpoints (lines 283, 547, 561, 630, 724, 808, 809, etc.) → `Breakpoints` constants.

---

## Implementation Order

1. Project setup: dependencies, `main.dart`, `App`, `GoRouter` placeholders, `usePathUrlStrategy`.
2. Theme system + design tokens + `ThemeCubit`.
3. Data models + `cv_default_data.dart` + `CvLocalRepository` + `CvCubit`.
4. Public page: static layout per section, then bind to `CvCubit`, then responsive.
5. Hero reveal + marquee (core animations only).
6. Dashboard shell + sidebar + 8 editor widgets.
7. `AuthCubit` + `PasswordDialog` + Edit FAB flow.
8. Settings editor: password change, export, import, reset.
9. `CvPdfService` + `Printing.layoutPdf` wiring on nav PDF button.
10. Responsive polish + cross-browser/device QA.
11. (Deferred v1.1) Mesh background, magnetic buttons, bento tilt, scroll-stack experience.

---

## Verification

After each phase, run:
```bash
flutter analyze
flutter test
```

End-to-end smoke (manual):
- `flutter run -d chrome` → public page renders Mohamed's data, theme toggles + persists across refresh, PDF button downloads `Mohamed_Khaled_Khira_CV.pdf`.
- Tap Edit FAB → enter `admin123` → land on `/dashboard`.
- Edit name in Personal → return to `/` → name updates everywhere (hero, footer, pdf filename).
- Export JSON → file downloads with full data shape including `cv_data_v7`-compatible fields.
- Import a previously HTML-exported JSON → state replaces after confirm.
- Reorder experience items via drag → order persists across refresh.
- Toggle visible on a project → public page hides it.
- Reset to defaults → Mohamed's seed data returns.
- `flutter run -d <ios-device>` and `-d <android-device>` → same flows; PDF uses the native share sheet.
- Production build: `flutter build web --release` succeeds with no errors.
