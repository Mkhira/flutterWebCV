/// The eight editor tabs from `<aside class="dash-sidebar">` (HTML 1735).
enum DashboardSection {
  personal('Personal'),
  summary('Profile'),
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
