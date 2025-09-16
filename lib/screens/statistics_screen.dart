import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.gradientStart,
            AppColors.gradientEnd,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            const CustomAppBar(),
            
            // Statistics Content
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Consumer<TaskProvider>(
                    builder: (context, taskProvider, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Page Title with Icon
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryPurple,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.bar_chart,
                                  color: AppColors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'İstatistiklerim',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Statistics Cards Grid
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 16,
                            childAspectRatio: 1.2,
                            children: [
                              _StatCard(
                                title: 'Bugün\nTamamlanan',
                                value: '${_getTodayCompletedCount(taskProvider)}',
                                color: const Color(0xFF00BCD4),
                                icon: Icons.today,
                              ),
                              _StatCard(
                                title: 'Güncel\nGörev',
                                value: '${taskProvider.todayTasks.length}',
                                color: AppColors.lightPink,
                                icon: Icons.assignment,
                              ),
                              _StatCard(
                                title: 'Toplam Görev',
                                value: '${taskProvider.tasks.length}',
                                color: const Color(0xFFB0BEC5),
                                icon: Icons.assignment_turned_in,
                              ),
                              _StatCard(
                                title: 'Başarı Oranı',
                                value: '${_getSuccessRate(taskProvider)}%',
                                color: const Color(0xFF8D6E63),
                                icon: Icons.trending_up,
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Category Distribution
                          _buildCategorySection(taskProvider),
                          
                          const SizedBox(height: 24),
                          
                          // Achievements Section
                          _buildAchievementsSection(taskProvider),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryPurple,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.category,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Kategori Dağılımı',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          taskProvider.tasks.isEmpty
              ? const Text(
                  'Henüz görev eklenmemiş',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    _CategoryBar(
                      label: 'Bugün',
                      count: taskProvider.todayTasks.length,
                      total: taskProvider.tasks.length,
                      color: AppColors.primaryPurple,
                    ),
                    const SizedBox(height: 8),
                    _CategoryBar(
                      label: 'Tamamlanan',
                      count: taskProvider.completedTasks.length,
                      total: taskProvider.tasks.length,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 8),
                    _CategoryBar(
                      label: 'Alışkanlıklar',
                      count: taskProvider.habitTasks.length,
                      total: taskProvider.tasks.length,
                      color: Colors.orange,
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(TaskProvider taskProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Başarılarım',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          taskProvider.completedTasks.isEmpty
              ? const Text(
                  'İlk başarını kazanmak için\ngörevlerini tamamlamaya başla!',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    if (taskProvider.completedTasks.length >= 1)
                      const _AchievementItem(
                        icon: Icons.star,
                        title: 'İlk Görev',
                        description: 'İlk görevini başarıyla tamamladın!',
                        isUnlocked: true,
                      ),
                    if (taskProvider.completedTasks.length >= 5)
                      const _AchievementItem(
                        icon: Icons.workspace_premium,
                        title: 'Süreklilik',
                        description: '5 görev tamamladın!',
                        isUnlocked: true,
                      ),
                    if (taskProvider.completedTasks.length >= 10)
                      const _AchievementItem(
                        icon: Icons.emoji_events,
                        title: 'Uzman',
                        description: '10 görev tamamladın!',
                        isUnlocked: true,
                      ),
                  ],
                ),
        ],
      ),
    );
  }

  int _getTodayCompletedCount(TaskProvider taskProvider) {
    final today = DateTime.now();
    return taskProvider.completedTasks.where((task) {
      return task.createdAt.year == today.year &&
             task.createdAt.month == today.month &&
             task.createdAt.day == today.day;
    }).length;
  }

  int _getSuccessRate(TaskProvider taskProvider) {
    if (taskProvider.tasks.isEmpty) return 0;
    return ((taskProvider.completedTasks.length / taskProvider.tasks.length) * 100).round();
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.white,
            size: 24,
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: AppColors.white.withOpacity(0.9),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _CategoryBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (count / total) : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AchievementItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isUnlocked;

  const _AchievementItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.amber.withOpacity(0.1) : AppColors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnlocked ? Colors.amber : AppColors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isUnlocked ? Colors.amber : AppColors.grey,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isUnlocked ? AppColors.textPrimary : AppColors.grey,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isUnlocked ? AppColors.textSecondary : AppColors.grey,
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