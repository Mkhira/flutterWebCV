/// Deployment-wide constants that are not CV content.
abstract final class SiteConfig {
  /// The only account allowed to publish. Pre-filled in the sign-in dialog;
  /// Firestore rules enforce it server-side by uid.
  static const ownerEmail = 'khaledkhaira@gmail.com';

  /// Public URL of the deployed site (Firebase Hosting).
  static const siteUrl = 'https://mohamed-khira-cv.web.app';
}
