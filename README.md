# 📚 StudyTrack - Üniversite Öğrencileri için Çalışma Takip Uygulaması

## 📋 Proje Özeti

**StudyTrack**, üniversite öğrencilerinin ders çalışma sürelerini takip etmelerini, istatistiklerini görüntülemelerini ve topluluk ile etkileşimde bulunmalarını sağlayan bir Flutter mobil uygulamasıdır.

## 🛠️ Kullanılan Teknolojiler

| Teknoloji | Versiyon | Kullanım Amacı |
|-----------|----------|----------------|
| **Flutter** | 3.x | Cross-platform mobil uygulama geliştirme |
| **Dart** | 3.x | Programlama dili |
| **Firebase Auth** | 4.16.0 | Kullanıcı kimlik doğrulama |
| **Cloud Firestore** | 4.14.0 | NoSQL veritabanı |
| **Firebase Storage** | 11.6.0 | Resim ve dosya depolama |
| **Provider** | 6.1.1 | State management |
| **fl_chart** | 0.66.0 | İstatistik grafikleri |
| **image_picker** | 1.0.7 | Galeri/kamera erişimi |
| **intl** | 0.18.1 | Tarih formatlama |

## 📁 Proje Yapısı

```
lib/
├── main.dart                 # Uygulama giriş noktası ve tema ayarları
├── models/
│   ├── app_user.dart         # Kullanıcı modeli
│   ├── study_session.dart    # Çalışma oturumu modeli
│   └── post.dart             # Topluluk paylaşım modeli
├── services/
│   ├── auth_service.dart     # Firebase Auth işlemleri
│   ├── database_service.dart # Firestore CRUD işlemleri
│   └── storage_service.dart  # Firebase Storage işlemleri
└── screens/
    ├── login_screen.dart     # Giriş ekranı
    ├── register_screen.dart  # Kayıt ekranı
    ├── home_screen.dart      # Ana navigasyon ekranı
    ├── dashboard_screen.dart # Ana sayfa / Dashboard
    ├── timer_screen.dart     # Zamanlayıcı ve manuel ekleme
    ├── statistics_screen.dart# İstatistik grafikleri
    ├── community_screen.dart # Topluluk paylaşımları
    └── profile_screen.dart   # Kullanıcı profili
```

## ✨ Özellikler

### 🔐 Kimlik Doğrulama
- E-posta ve şifre ile kayıt olma
- E-posta ve şifre ile giriş yapma
- Oturum yönetimi
- Çıkış yapma

### ⏱️ Zamanlayıcı
- Başlat/Durdur/Sıfırla kontrolları
- Gerçek zamanlı sayaç
- Otomatik çalışma kaydı (1+ dakika)
- **Manuel çalışma ekleme** (Saat + Dakika + Ders adı)

### 📊 İstatistikler
- Son 7 günlük çalışma grafiği (Bar chart)
- Günlük toplam çalışma süresi
- Haftalık toplam çalışma süresi
- Çalışma oturumları listesi

### 🏠 Dashboard
- Gradient arka plan tasarım
- Hoşgeldin mesajı
- Günlük/Haftalık istatistik kartları
- Hızlı erişim butonları
- Son çalışmalar listesi

### 👥 Topluluk
- Motivasyon paylaşımları
- Resimli paylaşım desteği
- Kullanıcı avatarları
- Zaman damgası

### 👤 Profil
- Profil fotoğrafı değiştirme
- Ad düzenleme
- Günlük hedef belirleme
- Hesap bilgileri görüntüleme

## 🎨 Tasarım

- **Renk Paleti**: Soft mavi pastel tonları (#7CB9E8)
- **Material Design 3** kullanımı
- **Gradient** arka planlar
- **Gölge efektleri** ile derinlik
- **Responsive** tasarım

## 🚀 Kurulum

1. **Depoyu klonlayın:**
```bash
git clone <repo-url>
cd studytrack
```

2. **Bağımlılıkları yükleyin:**
```bash
flutter pub get
```

3. **Firebase yapılandırması:**
   - Firebase Console'da proje oluşturun
   - `google-services.json` (Android) ve `GoogleService-Info.plist` (iOS) dosyalarını ekleyin
   - Firestore ve Authentication'ı etkinleştirin

4. **Uygulamayı çalıştırın:**
```bash
flutter run
```

## 📱 Ekran Görüntüleri

| Giriş | Dashboard | Zamanlayıcı | İstatistikler |
|-------|-----------|-------------|---------------|
| Login ekranı | Ana sayfa | Timer & Manuel ekleme | Grafikler |

## 🗄️ Veritabanı Yapısı (Firestore)

### users koleksiyonu
```json
{
  "id": "userId",
  "name": "Kullanıcı Adı",
  "email": "email@example.com",
  "profilePicUrl": "https://...",
  "dailyGoalMinutes": 120
}
```

### studySessions koleksiyonu
```json
{
  "id": "sessionId",
  "userId": "userId",
  "lessonName": "Matematik",
  "durationMin": 45,
  "date": "Timestamp"
}
```

### posts koleksiyonu
```json
{
  "id": "postId",
  "userId": "userId",
  "username": "Kullanıcı Adı",
  "message": "Bugün 3 saat çalıştım!",
  "imageUrl": "https://...",
  "timestamp": "Timestamp"
}
```

## 👨‍💻 Geliştirici

Bu proje Flutter ve Firebase kullanılarak geliştirilmiştir.

## 📄 Lisans

Bu proje eğitim amaçlı geliştirilmiştir.

---

**StudyTrack** © 2025 - Üniversite Öğrencileri için Çalışma Takip Uygulaması 📚✨
