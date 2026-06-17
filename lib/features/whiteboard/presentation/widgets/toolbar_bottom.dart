
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/whiteboard_controller.dart';

class ToolbarBottom extends StatelessWidget {
  const ToolbarBottom({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isDark = ctrl.isDarkMode;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Main tools row ──────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              runSpacing: 4,
              children: [
                _ToolBtn(icon: Icons.sticky_note_2_outlined, label: 'ملاحظة', tool: null, onTap: () {}),
                _ToolBtn(icon: Icons.edit_outlined, label: 'قلم', tool: DrawingTool.pen, onTap: () => ctrl.setTool(DrawingTool.pen)),
                _ToolBtn(icon: Icons.zoom_in_rounded, label: 'تكبير', tool: DrawingTool.zoom, onTap: () => ctrl.setTool(DrawingTool.zoom)),
                _ToolBtn(icon: Icons.lens_blur_rounded, label: 'تأثير', tool: null, onTap: () {}),
                _ToolBtn(icon: Icons.fiber_manual_record, label: 'تسجيل', tool: null, color: Colors.red, onTap: () {}),
                _ToolBtn(icon: Icons.text_fields_rounded, label: 'نص', tool: DrawingTool.text, onTap: () => ctrl.setTool(DrawingTool.text)),
                _ToolBtn(icon: Icons.note_alt_outlined, label: 'بطاقة', tool: null, onTap: () {}),
                _ToolBtn(icon: Icons.change_history_rounded, label: 'أشكال', tool: DrawingTool.triangle, onTap: () => ctrl.setTool(DrawingTool.triangle)),
                _ToolBtn(icon: Icons.horizontal_rule_rounded, label: 'خط', tool: DrawingTool.line, onTap: () => ctrl.setTool(DrawingTool.line)),
                _ToolBtn(icon: Icons.highlight_rounded, label: 'تظليل', tool: DrawingTool.highlighter, color: Colors.yellow.shade700, onTap: () => ctrl.setTool(DrawingTool.highlighter)),
                _ToolBtn(icon: Icons.edit_off_outlined, label: 'ممحاة', tool: DrawingTool.eraser, onTap: () => ctrl.setTool(DrawingTool.eraser)),
                _ToolBtn(icon: Icons.colorize_rounded, label: 'قطارة', tool: null, onTap: () {}),
                _ToolBtn(icon: Icons.pan_tool_alt_outlined, label: 'يد', tool: DrawingTool.hand, onTap: () => ctrl.setTool(DrawingTool.hand)),
                _ToolBtn(icon: Icons.near_me_rounded, label: 'تحديد', tool: DrawingTool.select, onTap: () => ctrl.setTool(DrawingTool.select)),
              ],
            ),
          ),
          // ── Secondary tools row ─────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              children: [
                _SmallToolBtn(icon: Icons.keyboard_arrow_left_rounded, label: 'رجوع', onTap: ctrl.undo, color: ctrl.canUndo ? null : Colors.grey),
                _SmallToolBtn(icon: Icons.text_snippet_outlined, label: 'نص٢', onTap: () {}),
                _SmallToolBtn(icon: Icons.calculate_outlined, label: 'حاسبة', onTap: () => _showCalculator(context)),
                _SmallToolBtn(icon: Icons.casino_outlined, label: 'عشوائي', onTap: () {}),
                _SmallToolBtn(icon: Icons.architecture_outlined, label: 'هندسة', onTap: () {}),
                _SmallToolBtn(icon: Icons.straighten_outlined, label: 'مسطرة', onTap: () {}),
                _SmallToolBtn(icon: Icons.timer_outlined, label: 'مؤقت', onTap: () {}),
                _SmallToolBtn(icon: Icons.grid_view_rounded, label: 'شبكة', onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCalculator(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360, maxHeight: 600),
          child: const _CalculatorPlaceholder(),
        ),
      ),
    );
  }
}

// ─── Tool button (main row) ────────────────────────────────────────────────

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final DrawingTool? tool;
  final Color? color;
  final VoidCallback onTap;

  const _ToolBtn({
    required this.icon,
    required this.label,
    required this.tool,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isActive = tool != null && ctrl.currentTool == tool;
    final isDark = ctrl.isDarkMode;

    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppConstants.animFast,
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withOpacity(0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isActive
                    ? AppColors.primary
                    : color ?? (isDark ? Colors.white70 : Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Small tool button (secondary row) ────────────────────────────────────

class _SmallToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _SmallToolBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isDark = ctrl.isDarkMode;

    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 42,
          height: 38,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 20,
            color: color ?? (isDark ? Colors.white54 : Colors.black54),
          ),
        ),
      ),
    );
  }
}

class _CalculatorPlaceholder extends StatelessWidget {
  const _CalculatorPlaceholder();

  @override
  Widget build(BuildContext context) {
    // Will be replaced with full CasioCalculatorWidget
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(
        child: Text(
          'الآلة الحاسبة\nقريباً',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 18, fontFamily: 'Cairo'),
        ),
      ),
    );
  }
}