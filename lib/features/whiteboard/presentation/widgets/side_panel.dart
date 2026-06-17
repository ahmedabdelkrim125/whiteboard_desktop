
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../controllers/whiteboard_controller.dart';

class SidePanel extends StatelessWidget {
  const SidePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return AnimatedSlide(
      duration: AppConstants.animNormal,
      offset: ctrl.isSidePanelOpen ? Offset.zero : const Offset(-1.2, 0),
      child: AnimatedOpacity(
        duration: AppConstants.animNormal,
        opacity: ctrl.isSidePanelOpen ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !ctrl.isSidePanelOpen,
          child: _PanelBody(),
        ),
      ),
    );
  }
}

class _PanelBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();
    final isDark = ctrl.isDarkMode;

    return Container(
      width: AppConstants.sidePanelWidth,
      constraints: const BoxConstraints(maxHeight: double.infinity),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E2E) : Colors.white,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(isDark: isDark),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BoardColorSection(isDark: isDark),
                  _Divider(),
                  _LayoutSection(isDark: isDark),
                  _Divider(),
                  _ExportSection(isDark: isDark),
                ],
              ),
            ),
          ),
          _Footer(),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  final bool isDark;
  const _PanelHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.read<WhiteboardController>();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سبورة الصباح',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'لوحة عمل لا نهاية لذكية',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Cairo',
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: ctrl.toggleSidePanel,
            icon: Icon(Icons.close, color: isDark ? Colors.white54 : Colors.black54),
          ),
        ],
      ),
    );
  }
}

// ─── Board Color ──────────────────────────────────────────────────────────

class _BoardColorSection extends StatelessWidget {
  final bool isDark;
  const _BoardColorSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('لون السبورة', isDark: isDark),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AppColors.boardColors.map((color) {
            final isSelected = ctrl.boardColor == color;
            return GestureDetector(
              onTap: () => ctrl.setBoardColor(color),
              child: AnimatedContainer(
                duration: AppConstants.animFast,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.withOpacity(0.4),
                    width: isSelected ? 2.5 : 1,
                  ),
                  boxShadow: isSelected
                      ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 6)]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Layout ───────────────────────────────────────────────────────────────

class _LayoutSection extends StatelessWidget {
  final bool isDark;
  const _LayoutSection({required this.isDark});

  static const _layouts = [
    (BoardLayout.plain, 'سادة'),
    (BoardLayout.grid, 'شبكة'),
    (BoardLayout.lined, 'مسطر'),
    (BoardLayout.narrowRuled, 'مسطر ضيق'),
    (BoardLayout.twoLines, 'سطرين معاً'),
    (BoardLayout.nineLines, '9 أسطر'),
    (BoardLayout.isometric, 'أيزوميتري\n(مثلث)'),
    (BoardLayout.dots, 'منقط\n(نقاط)'),
    (BoardLayout.binary, 'ثنائي\n(بيانيَ)'),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<WhiteboardController>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('تخطيط الأسطر والشبكة', isDark: isDark),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _layouts.map((entry) {
            final isSelected = ctrl.boardLayout == entry.$1;
            return GestureDetector(
              onTap: () => ctrl.setBoardLayout(entry.$1),
              child: AnimatedContainer(
                duration: AppConstants.animFast,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? Colors.white12 : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                  ),
                ),
                child: Text(
                  entry.$2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Cairo',
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.black87),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Export ───────────────────────────────────────────────────────────────

class _ExportSection extends StatelessWidget {
  final bool isDark;
  const _ExportSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('المشروع والتصدير', isDark: isDark),
        const SizedBox(height: 8),
        _ExportBtn(icon: Icons.save_outlined, label: 'حفظ السبورة', isDark: isDark, onTap: () {}),
        _ExportBtn(icon: Icons.upload_outlined, label: 'استيراد سبورة', isDark: isDark, onTap: () {}),
        _ExportBtn(icon: Icons.image_outlined, label: 'تصدير كصورة PNG', isDark: isDark, onTap: () {}),
        _ExportBtn(icon: Icons.photo_outlined, label: 'تصدير كصورة JPG', isDark: isDark, onTap: () {}),
        _ExportBtn(icon: Icons.help_outline, label: 'مساعد لوحة المفاتيح', isDark: isDark, onTap: () {}),
      ],
    );
  }
}

class _ExportBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _ExportBtn({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: isDark ? Colors.white60 : Colors.black54),
              const SizedBox(width: 10),
              Text(
                label,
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
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isDark;

  const _SectionTitle(this.title, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        fontFamily: 'Cairo',
        color: isDark ? Colors.white70 : Colors.black54,
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1),
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<WhiteboardController>().isDarkMode;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        'جميع الحقوق محفوظة ومسجلة للمطور',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 10,
          fontFamily: 'Cairo',
          color: isDark ? Colors.white24 : Colors.black26,
        ),
      ),
    );
  }
}