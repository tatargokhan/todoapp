import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import '../theme/app_theme.dart';
import '../utils/shadow_utils.dart';

class CategoryTabs extends StatelessWidget {
  const CategoryTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 20, 
        vertical: isSmallScreen ? 12 : 16
      ),
      child: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          return Row(
            children: [
              Expanded(
                child: _CategoryTab(
                  title: 'Bugün',
                  isSelected: taskProvider.selectedCategory == TaskCategory.today,
                  onTap: () => taskProvider.setSelectedCategory(TaskCategory.today),
                  isSmallScreen: isSmallScreen,
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 12),
              Expanded(
                child: _CategoryTab(
                  title: 'Tamamlanan',
                  isSelected: taskProvider.selectedCategory == TaskCategory.completed,
                  onTap: () => taskProvider.setSelectedCategory(TaskCategory.completed),
                  isSmallScreen: isSmallScreen,
                ),
              ),
              SizedBox(width: isSmallScreen ? 8 : 12),
              Expanded(
                child: _CategoryTab(
                  title: 'Alışkanlıklar',
                  isSelected: taskProvider.selectedCategory == TaskCategory.habits,
                  onTap: () => taskProvider.setSelectedCategory(TaskCategory.habits),
                  isSmallScreen: isSmallScreen,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isSmallScreen;

  const _CategoryTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.isSmallScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          vertical: isSmallScreen ? 10 : 12, 
          horizontal: isSmallScreen ? 12 : 16
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.white.withOpacity(0.9)
              : AppColors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? AppColors.white 
                : AppColors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected 
                ? AppColors.primaryPurple 
                : AppColors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: isSmallScreen ? 12 : null,
            shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
          ),
        ),
      ),
    );
  }
}