import 'package:flutter/material.dart';
import 'package:flutter_painter_v2/flutter_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import 'dart:ui' as ui;
class WhiteboardController extends ChangeNotifier {
  // Painter controller
  late PainterController painterController;

  // Tool state
  DrawingTool _currentTool = DrawingTool.pen;
  DrawingTool get currentTool => _currentTool;

  // Color
  Color _activeColor = Colors.black;
  Color get activeColor => _activeColor;

  // Stroke
  double _strokeWidth = AppConstants.defaultStrokeWidth;
  double get strokeWidth => _strokeWidth;

  // Opacity
  double _opacity = 1.0;
  double get opacity => _opacity;

  // Board
  Color _boardColor = Colors.white;
  Color get boardColor => _boardColor;

  BoardLayout _boardLayout = BoardLayout.plain;
  BoardLayout get boardLayout => _boardLayout;

  // Theme
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  // Panels visibility
  bool _isSidePanelOpen = false;
  bool get isSidePanelOpen => _isSidePanelOpen;

  bool _isPropertiesPanelOpen = false;
  bool get isPropertiesPanelOpen => _isPropertiesPanelOpen;

  // Scale / zoom
final double _scale = 1.0;
  double get scale => _scale;

  // History (undo/redo handled by PainterController)
  bool get canUndo => painterController.canUndo;
  bool get canRedo => painterController.canRedo;

  WhiteboardController() {
    _initPainterController();
    _loadPreferences();
  }

  void _initPainterController() {
    painterController = PainterController(
      settings: PainterSettings(
        freeStyle: FreeStyleSettings(
          color: _activeColor,
          strokeWidth: _strokeWidth,
        ),
        text: TextSettings(
          focusNode: FocusNode(),
          textStyle: TextStyle(
            color: _activeColor,
            fontSize: 24,
            fontFamily: 'Cairo',
          ),
        ),
        shape: ShapeSettings(
          paint: Paint()
            ..color = _activeColor
            ..strokeWidth = _strokeWidth
            ..style = PaintingStyle.stroke,
        ),
        scale: ScaleSettings(
          enabled: true,
          minScale: AppConstants.minBoardScale,
          maxScale: AppConstants.maxBoardScale,
        ),
      ),
    );
    _setToolOnController();
  }

  void _setToolOnController() {
    switch (_currentTool) {
      case DrawingTool.pen:
        painterController.freeStyleMode = FreeStyleMode.draw;
        break;
      case DrawingTool.highlighter:
        painterController.freeStyleMode = FreeStyleMode.draw;
        painterController.freeStyleStrokeWidth = _strokeWidth * 3;
        break;
      case DrawingTool.eraser:
        painterController.freeStyleMode = FreeStyleMode.erase;
        break;
      case DrawingTool.hand:
        painterController.freeStyleMode = FreeStyleMode.none;
        break;
      case DrawingTool.text:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.addText();
        break;
      case DrawingTool.select:
        painterController.freeStyleMode = FreeStyleMode.none;
        break;
      case DrawingTool.line:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.shapeFactory = LineFactory();
        break;
      case DrawingTool.arrow:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.shapeFactory = ArrowFactory();
        break;
      case DrawingTool.rectangle:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.shapeFactory = RectangleFactory();
        break;
      case DrawingTool.circle:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.shapeFactory = OvalFactory();
        break;
      // استبدل case DrawingTool.triangle بده:
      case DrawingTool.triangle:
        painterController.freeStyleMode = FreeStyleMode.none;
        painterController.shapeFactory =
            RectangleFactory(); // flutter_painter_v2 مش فيها Triangle factory جاهزة

        break;
      default:
        painterController.freeStyleMode = FreeStyleMode.draw;
    }
  }

  // ── Public API ─────────────────────────────────────────────────────

  void setTool(DrawingTool tool) {
    _currentTool = tool;
    _setToolOnController();
    notifyListeners();
  }

  void setColor(Color color) {
    _activeColor = color;
    final paintedColor = color.withOpacity(_opacity);
    painterController.freeStyleColor = paintedColor;
    painterController.textStyle = TextStyle(
      color: paintedColor,
      fontSize: 24,
      fontFamily: 'Cairo',
    );
    painterController.shapePaint = Paint()
      ..color = paintedColor
      ..strokeWidth = _strokeWidth
      ..style = PaintingStyle.stroke;
    notifyListeners();
  }

  void setStrokeWidth(double width) {
    _strokeWidth = width;
    painterController.freeStyleStrokeWidth = width;
    painterController.shapePaint = Paint()
      ..color = _activeColor.withOpacity(_opacity)
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    notifyListeners();
  }

  void setOpacity(double value) {
    _opacity = value;
    setColor(_activeColor); // re-apply with new opacity
    notifyListeners();
  }

  void setBoardColor(Color color) {
    _boardColor = color;
    _savePreferences();
    notifyListeners();
  }

  void setBoardLayout(BoardLayout layout) {
    _boardLayout = layout;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _savePreferences();
    notifyListeners();
  }

  void toggleSidePanel() {
    _isSidePanelOpen = !_isSidePanelOpen;
    if (_isSidePanelOpen) _isPropertiesPanelOpen = false;
    notifyListeners();
  }

  void togglePropertiesPanel() {
    _isPropertiesPanelOpen = !_isPropertiesPanelOpen;
    if (_isPropertiesPanelOpen) _isSidePanelOpen = false;
    notifyListeners();
  }

  void closePanels() {
    _isSidePanelOpen = false;
    _isPropertiesPanelOpen = false;
    notifyListeners();
  }

  void undo() {
    if (painterController.canUndo) {
      painterController.undo();
      notifyListeners();
    }
  }

  void redo() {
    if (painterController.canRedo) {
      painterController.redo();
      notifyListeners();
    }
  }

  void clearBoard() {
    painterController.clearDrawables();
    notifyListeners();
  }

  Future<ui.Image?> renderImage() async {
    return await painterController.renderImage(const Size(1920, 1080));
  }

  // ── Persistence ────────────────────────────────────────────────────

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(AppConstants.keyThemeMode) ?? false;
    _strokeWidth = prefs.getDouble(AppConstants.keyStrokeWidth) ?? 4.0;
    final colorValue = prefs.getInt(AppConstants.keyBoardColor);
    if (colorValue != null) {
      _boardColor = Color(colorValue);
    }
    notifyListeners();
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyThemeMode, _isDarkMode);
    await prefs.setDouble(AppConstants.keyStrokeWidth, _strokeWidth);
    await prefs.setInt(AppConstants.keyBoardColor, _boardColor.value);
  }

  @override
  void dispose() {
    painterController.dispose();
    super.dispose();
  }
}
