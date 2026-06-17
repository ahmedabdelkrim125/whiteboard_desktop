
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../controllers/whiteboard_controller.dart';
import '../widgets/canvas_area.dart';
import '../widgets/side_panel.dart';
import '../widgets/tool_properties_panel.dart';
import '../widgets/toolbar_bottom.dart';
import '../widgets/toolbar_top.dart';

class WhiteboardScreen extends StatelessWidget {
  const WhiteboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WhiteboardController(),
      child: const _WhiteboardView(),
    );
  }
}

class _WhiteboardView extends StatelessWidget {
  const _WhiteboardView();

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ctrl.boardColor,
        body: SafeArea(
          child: KeyboardListener(
            focusNode: FocusNode()..requestFocus(),
            onKeyEvent: (event) => _handleKeyEvent(event, ctrl),
            child: Stack(
              children: [
                // ── 1. Canvas (fills all space) ─────────────────────
                const Positioned.fill(child: CanvasArea()),

                // ── 2. Top toolbar ──────────────────────────────────
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: const ToolbarTop(),
                ),

                // ── 3. Bottom toolbar ───────────────────────────────
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: const ToolbarBottom(),
                ),

                // ── 4. Side panel (left / RTL: start) ───────────────
                Positioned(
                  top: AppConstants.toolbarHeight + 16,
                  bottom: AppConstants.bottomToolbarHeight + 16,
                  left: 0,
                  child: const SidePanel(),
                ),

                // ── 5. Properties panel (right / RTL: end) ──────────
                Positioned(
                  top: AppConstants.toolbarHeight + 16,
                  bottom: AppConstants.bottomToolbarHeight + 16,
                  right: 0,
                  child: const ToolPropertiesPanel(),
                ),

                // ── 6. FABs (side panel + properties toggle) ────────
                Positioned(
                  top: AppConstants.toolbarHeight + 20,
                  left: ctrl.isSidePanelOpen
                      ? AppConstants.sidePanelWidth + 4
                      : 4,
                  child: _PanelToggleFab(
                    icon: ctrl.isSidePanelOpen
                        ? Icons.chevron_left
                        : Icons.menu_rounded,
                    onTap: ctrl.toggleSidePanel,
                    isDark: ctrl.isDarkMode,
                  ),
                ),
                Positioned(
                  top: AppConstants.toolbarHeight + 20,
                  right: ctrl.isPropertiesPanelOpen
                      ? AppConstants.propertiesPanelWidth + 4
                      : 4,
                  child: _PanelToggleFab(
                    icon: ctrl.isPropertiesPanelOpen
                        ? Icons.chevron_right
                        : Icons.tune_rounded,
                    onTap: ctrl.togglePropertiesPanel,
                    isDark: ctrl.isDarkMode,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleKeyEvent(KeyEvent event, WhiteboardController ctrl) {
    if (event is! KeyDownEvent) return;

    final isCtrl = HardwareKeyboard.instance.isControlPressed;
    final isShift = HardwareKeyboard.instance.isShiftPressed;

    if (isCtrl && event.logicalKey == LogicalKeyboardKey.keyZ && !isShift) {
      ctrl.undo();
    } else if (isCtrl &&
        (event.logicalKey == LogicalKeyboardKey.keyY ||
            (event.logicalKey == LogicalKeyboardKey.keyZ && isShift))) {
      ctrl.redo();
    } else if (event.logicalKey == LogicalKeyboardKey.keyP) {
      ctrl.setTool(DrawingTool.pen);
    } else if (event.logicalKey == LogicalKeyboardKey.keyE) {
      ctrl.setTool(DrawingTool.eraser);
    } else if (event.logicalKey == LogicalKeyboardKey.keyT) {
      ctrl.setTool(DrawingTool.text);
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      ctrl.closePanels();
    }
  }
}

// ─── Panel toggle FAB ─────────────────────────────────────────────────────

class _PanelToggleFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _PanelToggleFab({
    required this.icon,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppConstants.animFast,
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }
}