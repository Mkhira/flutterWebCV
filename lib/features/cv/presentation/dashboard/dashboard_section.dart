/// The editor tabs from `<aside class="dash-sidebar">` (HTML 1735), plus
/// "Site copy" for the public page's wording (headings, buttons, banner).
enum DashboardSection {
  personal('Personal'),
  summary('Profile'),
  siteCopy('Site copy'),
  experience('Experience'),
  skills('Stack'),
  projects('Projects'),
  education('Education'),
  languages('Languages'),
  publications('Publications'),
  settings('Settings');

  const DashboardSection(this.label);

  final String label;
}
