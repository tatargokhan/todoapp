import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../utils/shadow_utils.dart';

class EmptyState extends StatelessWidget {
  final TaskCategory category;

  const EmptyState({
    super.key,
    required this.category,
  });

  String _getEmptyMessage() {
    switch (category) {
      case TaskCategory.today:
        return 'Bugün için görev yok!';
      case TaskCategory.completed:
        return 'Henüz tamamlanan görev yok!';
      case TaskCategory.habits:
        return 'Alışkanlıklarınızı ekleyin!';
    }
  }

  String _getEmptySubtitle() {
    switch (category) {
      case TaskCategory.today:
        return 'Yeni görev eklemek için + butonuna bas';
      case TaskCategory.completed:
        return 'Görevleri tamamladığında burada görünecek';
      case TaskCategory.habits:
        return 'Düzenli tekrar eden görevlerinizi buradan takip edin. Alışkanlıklar her gün, hafta veya ay tekrar eden özel görevlerdir.';
    }
  }

  IconData _getEmptyIcon() {
    switch (category) {
      case TaskCategory.today:
        return Icons.today_outlined;
      case TaskCategory.completed:
        return Icons.check_circle_outline;
      case TaskCategory.habits:
        return Icons.repeat_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryPurple,
                  AppColors.secondaryPurple,
                ],
              ),
              borderRadius: BorderRadius.circular(60),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPurple.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              _getEmptyIcon(),
              size: 60,
              color: AppColors.white,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            _getEmptyMessage(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 12),
          
          Text(
            _getEmptySubtitle(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}