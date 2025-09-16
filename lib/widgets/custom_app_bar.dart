import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../utils/shadow_utils.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Günaydın';
    } else if (hour < 17) {
      return 'İyi günler';
    } else {
      return 'İyi akşamlar';
    }
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    final weekdays = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
    ];
    
    return '${now.day} ${months[now.month - 1]} ${now.year} ${weekdays[now.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      child: Row(
        children: [
          Expanded(
            child: Consumer<UserProvider>(
              builder: (context, userProvider, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${_getGreeting()} ',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: isSmallScreen ? 18 : 22,
                              shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
                            ),
                          ),
                        ),
                        Text(
                          '👋',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: isSmallScreen ? 18 : 22,
                            shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userProvider.user?.name ?? 'Kullanıcı',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 24 : 28,
                        shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCurrentDate(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withOpacity(0.8),
                        fontSize: isSmallScreen ? 14 : 16,
                        shadows: ShadowUtils.validateShadows([]), // Ensure no shadow issues
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}