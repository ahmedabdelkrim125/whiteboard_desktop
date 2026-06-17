
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/whiteboard_controller.dart';

class ToolPropertiesPanel extends StatelessWidget {
  const ToolPropertiesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return AnimatedSlide(
      duration: AppConstants.animNormal,
      offset: ctrl.isPropertiesPanelOpen ? Offset.zero : const Offset(1.2, 0),
      child: AnimatedOpacity(
        duration: AppConstants.animNormal,
        opacity: ctrl.isPropertiesPanelOpen ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !ctrl.isPropertiesPanelOpen,
          child: _PropertiesBody(),
        ),
      ),
    );
  }
}

class _PropertiesBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isDark = ctrl.isDarkMode;

    return Container(
      width: AppConstants.propertiesPanelWidth,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          bottomLeft: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'خصائص الأداة',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: ctrl.togglePropertiesPanel,
                  icon: Icon(Icons.close, size: 18,
                      color: isDark ? Colors.white54 : Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Active color
            _SectionLabel('اللون النشط', isDark: isDark),
            const SizedBox(height: 8),
            _ColorPalette(),
            const SizedBox(height: 16),

            // Brush size
            _SectionLabel(
              'حجم الفرشاة / الخط: ${ctrl.strokeWidth.toInt()}px',
              isDark: isDark,
            ),
            Slider(
              value: ctrl.strokeWidth,
              min: AppConstants.minStrokeWidth,
              max: AppConstants.maxStrokeWidth,
              activeColor: ctrl.activeColor,
              onChanged: ctrl.setStrokeWidth,
            ),
            const SizedBox(height: 8),

            // Opacity
            _SectionLabel(
              'درجة الشفافية: ${(ctrl.opacity * 100).toInt()}%',
              isDark: isDark,
            ),
            Slider(
              value: ctrl.opacity,
              min: 0.1,
              max: 1.0,
              activeColor: AppColors.primary,
              onChanged: ctrl.setOpacity,
            ),
            const SizedBox(height: 16),

            // Import media
            _SectionLabel('استيراد وسائط وتطبيقات', isDark: isDark),
            const SizedBox(height: 8),
            _MediaBtn(
              icon: Icons.image_outlined,
              label: 'إدراج صورة من الجهاز',
              isDark: isDark,
              onTap: () {},
            ),
            const SizedBox(height: 6),
            _MediaBtn(
              icon: Icons.picture_as_pdf_outlined,
              label: 'شرح ملف عرض PDF',
              isDark: isDark,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Color palette ────────────────────────────────────────────────────────

class _ColorPalette extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...AppColors.drawingColors.take(8).map((color) {
          final isSelected = ctrl.activeColor == color;
          return GestureDetector(
            onTap: () => ctrl.setColor(color),
            child: AnimatedContainer(
              duration: AppConstants.animFast,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.3),
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 6)]
                    : null,
              ),
            ),
          );
        }),
        // Color wheel button
        GestureDetector(
          onTap: () => _showColorPicker(context),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(colors: [
                Colors.red, Colors.orange, Colors.yellow,
                Colors.green, Colors.blue, Colors.purple, Colors.red,
              ]),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
          ),
        ),
      ],
    );
  }

  void _showColorPicker(BuildContext context) {
    // Full color picker dialog (can use flutter_colorpicker package)
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اختر لون', style: TextStyle(fontFamily: 'Cairo')),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppColors.drawingColors.map((color) {
            return GestureDetector(
              onTap: () {
                context.read<WhiteboardController>().setColor(color);
                Navigator.pop(ctx);
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إغلاق', style: TextStyle(fontFamily: 'Cairo')),
          )
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  final bool isDark;

  const _SectionLabel(this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        fontFamily: 'Cairo',
        color: isDark ? Colors.white60 : Colors.black54,
      ),
    );
  }
}

class _MediaBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _MediaBtn({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDark ? Colors.white12 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isDark ? Colors.white60 : Colors.black54),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Cairo',
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}