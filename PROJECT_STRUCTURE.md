# TaskFlow - Todo App

Bu Flutter uygulaması, kullanıcının önce ismini girmesini ve ardından 4 sayfalı alt navigasyon ile görev yönetimi yapabileceği ana ekrana geçmesini sağlar.

## Proje Yapısı

```
lib/
├── main.dart                     # Ana uygulama dosyası ve navigator
├── models/
│   ├── user_model.dart          # Kullanıcı veri modeli
│   └── task_model.dart          # Görev veri modeli
├── providers/
│   ├── user_provider.dart       # Kullanıcı state yönetimi
│   └── task_provider.dart       # Görev state yönetimi
├── screens/
│   ├── splash_screen.dart       # Açılış ekranı
│   ├── name_input_screen.dart   # İsim girişi ekranı
│   ├── main_navigation.dart     # Alt navigasyon ana yapısı
│   ├── home_screen.dart         # Ana görev yönetimi ekranı
│   ├── calendar_screen.dart     # Takvim sayfası
│   ├── statistics_screen.dart   # İstatistik sayfası
│   └── settings_screen.dart     # Ayarlar sayfası
├── widgets/
│   ├── custom_app_bar.dart      # Özel app bar bileşeni
│   ├── category_tabs.dart       # Kategori seçim sekmeleri
│   ├── empty_state.dart         # Boş durum gösterimi
│   └── add_task_button.dart     # Görev ekleme butonu ve formu
└── theme/
    └── app_theme.dart           # Uygulama teması ve renkler
```

## Özellikler

### 1. Açılış Akışı
- **Splash Screen**: 2 saniye süren animasyonlu açılış ekranı
- **İsim Girişi**: Kullanıcının ismini alma ve kaydetme (minimum 1 karakter)
- **Ana Ekran**: Alt navigasyon ile 4 sayfa

### 2. Alt Navigasyon Sayfaları

#### 🏠 **Ana Sayfa**
- Görev ekleme, düzenleme, silme
- Kategori bazlı filtreleme (Bugün, Tamamlanan, Alışkanlıklar)
- Boş durum gösterimi
- Floating action button ile görev ekleme

#### 📅 **Takvim**
- Aylık takvim görünümü
- Bugünü vurgulama
- Tarih seçimi
- Aylık tamamlanan görev sayısı
- Türkçe ay ve gün isimleri

#### 📊 **İstatistik**
- Bugün tamamlanan görev sayısı
- Güncel görev sayısı
- Toplam görev sayısı
- Başarı oranı hesaplama
- Kategori dağılımı (progress bar ile)
- Başarı rozetleri sistemi

#### ⚙️ **Ayarlar**
- **Görünüm**: Karanlık mod toggle (henüz aktif değil)
- **Bildirimler**: Görev hatırlatmaları toggle
- **Veri Yönetimi**: 
  - Verileri dışa aktarma (placeholder)
  - İsim değiştirme (dialog ile)
- **Hakkında**: 
  - Uygulama bilgileri
  - Gizlilik politikası

### 3. Gelişmiş Özellikler
- **Dynamic Data**: Tüm veriler SharedPreferences ile cihazda saklanır
- **Real-time Updates**: Provider ile reactive state yönetimi
- **Smart Validation**: İsim girişi için sadece boş olmama kontrolü
- **Achievement System**: Görev tamamlama bazlı rozet sistemi
- **Statistics Calculation**: Otomatik başarı oranı hesaplama

### 4. UI/UX Geliştirmeleri
- **Consistent Design**: Tüm sayfalarda aynı header ve tab yapısı
- **Smart FAB**: Floating action button sadece ana sayfada görünür
- **Gradient Backgrounds**: Tüm sayfalarda tutarlı gradient tasarım
- **Interactive Elements**: Animasyonlu butonlar ve geçişler
- **Empty States**: Her kategori için özel boş durum mesajları

## Kullanılan Paketler

- `provider: ^6.1.2` - State yönetimi
- `shared_preferences: ^2.2.2` - Lokal veri saklama
- `cupertino_icons: ^1.0.6` - İkonlar

## Çalıştırma

```bash
flutter pub get
flutter run
```

## Ekran Akışı

1. **Splash Screen** → TaskFlow logosu ve "Hedeflerine ulaş!" mesajı
2. **Name Input Screen** → Kullanıcıdan isim isteme (minimum 1 karakter)
3. **Main Navigation** → 4 sayfalı alt navigasyon:
   - Ana Sayfa (görev yönetimi)
   - Takvim (aylık görünüm)
   - İstatistik (analitik veriler)
   - Ayarlar (uygulama ayarları)

## Veri Yönetimi

- **User Data**: İsim ve son erişim tarihi
- **Task Data**: Görev başlığı, açıklama, kategori, tamamlanma durumu
- **Local Storage**: Tüm veriler cihazda SharedPreferences ile saklanır
- **No External Dependencies**: İnternet bağlantısı gerektirmez

## Renkler ve Tema

- **Primary Purple**: #7B7CFF
- **Secondary Purple**: #9A82DB  
- **Pink Gradient**: #FFB6C1 → #FF69B4
- **Card Background**: #FFF0F5
- **Text Colors**: #2D3748 (primary), #718096 (secondary)

Bu yapı, tamamen modüler, genişletilebilir ve kullanıcı dostu bir architecture sağlar.