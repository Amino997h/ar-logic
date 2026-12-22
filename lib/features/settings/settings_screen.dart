import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final bool showGrid;
  final ValueChanged<bool> onToggleGrid;

  const SettingsScreen({
    super.key,
    required this.showGrid,
    required this.onToggleGrid,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات • Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildInfoCard(
            icon: Icons.cloud_off_rounded,
            color: AppTheme.accentEmerald,
            title: 'وضع الأوفلاين بالكامل (Offline)',
            subtitle:
                'جميع الكائنات ومحرك القرارات الذكي يعملان محلياً على هاتفك بدون إنترنت وبدون أي حسابات أو مفاتيح API.',
          ),
          const SizedBox(height: 14),
          _buildInfoCard(
            icon: Icons.view_in_ar_rounded,
            color: AppTheme.accentCyan,
            title: 'الكائنات ثلاثية الأبعاد المدمجة',
            subtitle:
                'تم رسم القطة والكلب والديناصور والطائر برمجياً بالكود مباشرة داخل التطبيق مع حركات وظلال أرضية دون الحاجة لأي ملفات خارجية.',
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white10),
            ),
            child: SwitchListTile(
              value: showGrid,
              onChanged: onToggleGrid,
              activeThumbColor: AppTheme.accentCyan,
              title: const Text('إظهار شبكة الأسطح المكانية'),
              subtitle: const Text(
                'عرض خطوط العمق والسطح المكتشف في الشاشة الرئيسية',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'AR LOGIC • v1.0.0 Offline Edition',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
