import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/whiteboard_controller.dart';

class ToolbarTop extends StatelessWidget {
  const ToolbarTop({super.key});

  static const _emojis = ['❤️', '👍', '⭐', '🔥', '✅', '❓', '🎉', '👏'];

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isDark = ctrl.isDarkMode;

    return Container(
      height: AppConstants.toolbarHeight,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ── Left: Emoji reactions ──────────────────
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: _emojis
                    .map((e) => _EmojiButton(emoji: e))
                    .toList(),
              ),
            ),
          ),

          _Divider(),

          // ── Right: Action buttons ──────────────────
          _TopActionButton(
            icon: Icons.refresh_rounded,
            tooltip: 'تحديث',
            color: AppColors.primary,
            onTap: ctrl.clearBoard,
          ),
          _TopActionButton(
            icon: Icons.edit_rounded,
            tooltip: 'قلم',
            isActive: ctrl.currentTool == DrawingTool.pen,
            onTap: () => ctrl.setTool(DrawingTool.pen),
          ),
          _TopActionButton(
            icon: Icons.home_rounded,
            tooltip: 'الرئيسية',
            color: AppColors.primary,
            onTap: () {},
          ),

          _Divider(),

          // Night mode toggle
          GestureDetector(
            onTap: ctrl.toggleDarkMode,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? Colors.white12 : const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    size: 16,
                    color: isDark ? Colors.amber : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isDark ? 'ليلي' : 'نهاري',
                    style: TextStyle(
                      fontSize: 13,
                      fontFamily: 'Cairo',
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _EmojiButton extends StatelessWidget {
  final String emoji;
  const _EmojiButton({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: emoji,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }
}

class _TopActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final Color? color;
  final VoidCallback onTap;

  const _TopActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(8),
          decoration: isActive
              ? BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                )
              : null,
          child: Icon(
            icon,
            size: 22,
            color: color ?? (ctrl.isDarkMode ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: Colors.grey.withOpacity(0.25),
      margin: const EdgeInsets.symmetric(horizontal: 6),
    );
  }
}