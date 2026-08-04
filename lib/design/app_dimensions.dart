class AppSize {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const double navbarHeight = 64;
  static const double sidebarWidth = 264;

  static const double avatar = 44;
  static const double cardRadius = 8;
  static const double controlRadius = 6;
  static const double pillRadius = 9999;
}

double liveCardAspectRatio(int columns) {
  if (columns <= 2) return 1.05;
  if (columns == 3) return 1.22;
  if (columns <= 4) return 1.3;
  return 1.35;
}
