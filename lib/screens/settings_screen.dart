import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/notification_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            
            // Settings Content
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
                  child: Column(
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
                              Icons.settings,
                              color: AppColors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Ayarlar',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Notifications Section
                      Consumer<NotificationProvider>(
                        builder: (context, notificationProvider, child) {
                          return _SettingsSection(
                            icon: Icons.notifications,
                            title: 'Bildirimler',
                            items: [
                              _SettingsItem(
                                icon: Icons.notifications_active,
                                title: 'Bildirimler',
                                subtitle: notificationProvider.notificationsEnabled 
                                    ? 'Bildirimler açık' 
                                    : 'Bildirimler kapalı',
                                trailing: Switch(
                                  value: notificationProvider.notificationsEnabled,
                                  onChanged: (value) {
                                    notificationProvider.setNotificationsEnabled(value);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          value 
                                              ? 'Bildirimler açıldı' 
                                              : 'Bildirimler kapatıldı',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  activeColor: AppColors.primaryPurple,
                                ),
                              ),
                              if (notificationProvider.notificationsEnabled) ...[
                                _SettingsItem(
                                  icon: Icons.alarm,
                                  title: 'Görev Hatırlatmaları',
                                  subtitle: 'Belirlenen saatlerde bildirim al',
                                  trailing: Switch(
                                    value: notificationProvider.taskRemindersEnabled,
                                    onChanged: (value) {
                                      notificationProvider.setTaskRemindersEnabled(value);
                                    },
                                    activeColor: AppColors.primaryPurple,
                                  ),
                                ),
                                _SettingsItem(
                                  icon: Icons.celebration,
                                  title: 'Tamamlama Bildirimleri',
                                  subtitle: 'Görev tamamlandığında bildirim göster',
                                  trailing: Switch(
                                    value: notificationProvider.completionNotificationsEnabled,
                                    onChanged: (value) {
                                      notificationProvider.setCompletionNotificationsEnabled(value);
                                    },
                                    activeColor: AppColors.primaryPurple,
                                  ),
                                ),
                                _SettingsItem(
                                  icon: Icons.nightlight_round,
                                  title: 'Gün Sonu Hatırlatmaları',
                                  subtitle: 'Tamamlanmamış görevler için akşam bildirimi',
                                  trailing: Switch(
                                    value: notificationProvider.endOfDayRemindersEnabled,
                                    onChanged: (value) {
                                      notificationProvider.setEndOfDayRemindersEnabled(value);
                                    },
                                    activeColor: AppColors.primaryPurple,
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Data Section
                      _SettingsSection(
                        icon: Icons.storage,
                        title: 'Veri',
                        items: [
                          _SettingsItem(
                            icon: Icons.cloud_upload,
                            title: 'Verileri Dışa Aktar',
                            subtitle: 'Görevlerini yedekle',
                            onTap: () => _showExportDialog(context),
                          ),
                          Consumer<UserProvider>(
                            builder: (context, userProvider, child) {
                              return _SettingsItem(
                                icon: Icons.edit,
                                title: 'İsim Değiştir',
                                subtitle: 'Mevcut: ${userProvider.user?.name ?? "Kullanıcı"}',
                                onTap: () => _showChangeNameDialog(context),
                              );
                            },
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // About Section
                      _SettingsSection(
                        icon: Icons.info,
                        title: 'Hakkında',
                        items: [
                          _SettingsItem(
                            icon: Icons.app_settings_alt,
                            title: 'Uygulama Hakkında',
                            subtitle: 'Versiyon 1.0.0',
                            onTap: () => _showAboutDialog(context),
                          ),
                          _SettingsItem(
                            icon: Icons.privacy_tip,
                            title: 'Gizlilik Politikası',
                            subtitle: 'Veri kullanımı hakkında bilgi',
                            onTap: () => _showPrivacyDialog(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeNameDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İsim Değiştir'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Yeni İsim',
            hintText: 'Yeni isminizi girin',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isNotEmpty) {
                await userProvider.saveUser(nameController.text.trim());
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('İsim başarıyla değiştirildi!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Verileri Dışa Aktar'),
        content: const Text(
          'Görev verileriniz sadece bu cihazda tutulmaktadır. '
          'Bu özellik henüz geliştirilme aşamasındadır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('TaskFlow Hakkında'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TaskFlow',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('Versiyon: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'TaskFlow, görevlerinizi organize etmenize ve hedeflerinize ulaşmanıza yardımcı olan basit ve etkili bir görev yönetimi uygulamasıdır.',
            ),
            SizedBox(height: 12),
            Text(
              'Özellikler:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('• Görev ekleme ve düzenleme'),
            Text('• Kategori bazlı organizasyon'),
            Text('• İstatistik takibi'),
            Text('• Takvim görünümü'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gizlilik Politikası'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Veri Toplama',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'TaskFlow uygulaması sadece cihazınızda yerel olarak veri saklar. '
                'Hiçbir kişisel veri sunucularımıza gönderilmez.',
              ),
              SizedBox(height: 12),
              Text(
                'Saklanan Veriler',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                '• Kullanıcı adı\n'
                '• Oluşturulan görevler\n'
                '• Uygulama tercihleri',
              ),
              SizedBox(height: 12),
              Text(
                'Veri Güvenliği',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Tüm verileriniz cihazınızda güvenli bir şekilde saklanır ve '
                'sadece siz erişebilirsiniz.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> items;

  const _SettingsSection({
    required this.icon,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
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
                child: Icon(
                  icon,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items,
        ],
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (onTap != null && trailing == null)
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}