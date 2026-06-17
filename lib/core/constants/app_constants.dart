class AppConstants {
  // Toolbar
  static const double toolbarHeight = 60.0;
  static const double bottomToolbarHeight = 120.0;
  static const double sidePanelWidth = 240.0;
  static const double propertiesPanelWidth = 200.0;

  // Drawing defaults
  static const double defaultStrokeWidth = 4.0;
  static const double minStrokeWidth = 1.0;
  static const double maxStrokeWidth = 50.0;
  static const double defaultOpacity = 1.0;
  static const double defaultEraserSize = 20.0;

  // Board
  static const double defaultBoardScale = 1.0;
  static const double minBoardScale = 0.1;
  static const double maxBoardScale = 10.0;

  // Animation
  static const Duration animFast = Duration(milliseconds: 150);
  static const Duration animNormal = Duration(milliseconds: 250);
  static const Duration animSlow = Duration(milliseconds: 400);

  // Storage keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyBoardColor = 'board_color';
  static const String keyLastTool = 'last_tool';
  static const String keyStrokeWidth = 'stroke_width';
  static const String keyLocale = 'locale';
}

enum BoardLayout {
  plain,
  lined,
  grid,
  dots,
  twoLines,
  nineLines,
  narrowRuled,
  isometric,
  binary,
}

enum DrawingTool {
  pen,
  highlighter,
  eraser,
  select,
  text,
  line,
  arrow,
  rectangle,
  circle,
  triangle,
  zoom,
  hand,
  laser,
}

enum ShapeType {
  line,
  arrow,
  rectangle,
  circle,
  triangle,
}