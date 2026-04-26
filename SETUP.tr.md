# CampusKnock — Kurulum Kılavuzu

> Dil: **Türkçe** · [English](SETUP.md)

Bu doküman projeyi sıfırdan klonlayan bir geliştiricinin sistemi çalışır hale getirmesi için gereken tüm adımları kapsar.

---

## Spark mı, Blaze mi?

| Özellik | Spark (Ücretsiz) | Blaze (Ücretli) |
|---|---|---|
| Manuel randevu onay/red | ✅ | ✅ |
| Push bildirimleri (mobil) | ✅ (uygulamadan FCM HTTP v1) | ✅ (Cloud Functions — daha güvenli) |
| Hatırlatıcı bildirimler | ❌ | ✅ (Cloud Functions) |
| Süresi geçmiş randevuları otomatik reddet | ❌ | ✅ |
| Süresi dolmuş Zoom toplantılarını otomatik kapat | ❌ | ✅ |
| Cloud Functions | ❌ | ✅ |

Spark ile başlayıp sonra Blaze'e geçebilirsin. Bu dokümanda her iki plan için adımlar etiketlenmiştir.

---

## Gitignore'a Alınan Dosyalar

Bu dosyalar repoda **bulunmaz** — her geliştirici kendi ortamı için oluşturur:

| Dosya | Nasıl oluşturulur |
|---|---|
| `lib/firebase_options.dart` | `flutterfire configure` |
| `android/app/google-services.json` | `flutterfire configure` |
| `ios/Runner/GoogleService-Info.plist` | `flutterfire configure` |
| `.env` | `cp .env.example .env` |
| `functions/.env` | `cp functions/.env.example functions/.env` |
| `assets/service_account.json` | Firebase Console → Service Accounts → Generate key (bkz. §9) |
| `web/firebase-messaging-sw.js` | `cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js` (bkz. §3) |

---

## 1. Ön Koşullar

- Flutter SDK (≥ 3.8.0)
- Firebase CLI: `npm install -g firebase-tools`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`
- Node.js 22+ **(yalnızca Blaze — Cloud Functions için)**

---

## 2. Firebase Projesi Oluştur

1. [Firebase Console](https://console.firebase.google.com) → **Add project** → proje adı gir (örn. `campusknock`).
2. **Authentication** → Sign-in method → **Email/Password** → Enable.
3. **Firestore Database** → Create database → **Production mode** → region seç (örn. `eur3`).
4. **Project Settings** → **Your apps** → Android, iOS ve Web uygulamalarını kaydet.

> **Yalnızca Blaze:** Firebase Console → sol alt → **Upgrade to Blaze** → kart bilgilerini gir (ücretsiz kotada kalsan bile gerekli).

---

## 3. FlutterFire Yapılandırması

Proje kök dizininde çalıştır:

```bash
firebase login
flutterfire configure
```

Bu komut şu dosyaları otomatik oluşturur:
- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

### Web push service worker

`flutterfire configure` FCM web service worker dosyasını **oluşturmaz**. Şablondan kopyalayıp `web` config değerlerini `lib/firebase_options.dart`'tan al:

```bash
cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js
```

Ardından `web/firebase-messaging-sw.js` dosyasını aç ve `YOUR_*` placeholder'larını `lib/firebase_options.dart` içindeki `web` girdisinden gelen değerlerle değiştir (apiKey, appId, messagingSenderId, projectId, authDomain, storageBucket).

> Web build kullanmıyorsan bu adımı atla. Mobil uygulama bu dosya olmadan da çalışır; yalnızca tarayıcıdaki background push bildirimleri için gerekli.

---

## 4. .env Dosyası

Şablonu kopyala:

```bash
cp .env.example .env
```

### Spark için minimum `.env`:

```env
ENABLE_CLOUD_FUNCTIONS=false
FCM_VAPID_KEY=
ZOOM_ACCOUNT_ID=
ZOOM_CLIENT_ID=
ZOOM_CLIENT_SECRET=
```

### Blaze için tam `.env`:

```env
ENABLE_CLOUD_FUNCTIONS=true
FCM_VAPID_KEY=<Firebase Console → Project Settings → Cloud Messaging → Web Push certificates → Key pair>
ZOOM_ACCOUNT_ID=         # İsteğe bağlı — bkz. §10
ZOOM_CLIENT_ID=          # İsteğe bağlı
ZOOM_CLIENT_SECRET=      # İsteğe bağlı
```

`FCM_VAPID_KEY` oluşturmak için: Firebase Console → Project Settings → Cloud Messaging → Web Push certificates → **Generate key pair** → değeri kopyala.

---

## 5. Firestore Rules & Indexes Dağıt

§3'teki `firebase login` komutu tamamlandıysa, rules ve index'leri dağıt:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

Bu adım olmadan güvenlik kuralları devreye girmez ve birden fazla alan içeren sorgular index hatası verir.

---

## 6. Bağımlılıkları Kur

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

---

## 7. İlk Kurulum — Admin & Seed Verileri

İlk çalıştırmada veritabanı tamamen boştur. Admin hesabı olmadan sistem yapılandırılamaz.

---

**Adım 1 — Hesap oluştur**
Uygulamayı çalıştır → Sign Up ekranından normal kayıt yap (e-posta + şifre).

**Adım 2 — Rolü Firestore'dan ayarla**
[Firebase Console](https://console.firebase.google.com) → Firestore → `users` koleksiyonu → yeni oluşturulan belgeyi bul → `role` alanını `admin` yap:

```
users/{uid}
  role: "admin"          ← bunu değiştir
  isActive: true
  firstName: "..."
  ...
```

Artık o hesapla giriş yapınca Admin Shell açılır.

**Adım 3 — Seed verilerini ekle**
Admin olarak giriş yaptıktan sonra şu sırayla ekle:

1. **Bölüm ekle** *(önce bu — öğrenci kaydı için zorunlu)*
   Admin → Ayarlar → Bölümler → Yeni Bölüm
2. **Ret nedenleri ekle** *(instructor reddetme akışı için zorunlu)*
   Admin → Ayarlar → Ret Nedenleri → "+"
3. **Instructor ekle**
   Admin → Öğretmenler → "+"

Her üç ekranda CSV ile toplu yükleme seçeneği de bulunur. `assets/seed/` altında örnek CSV dosyaları hazır:

| Dosya | İçerik |
|---|---|
| `assets/seed/departments.csv` | 10 örnek bölüm |
| `assets/seed/rejection_reasons.csv` | 4 ret + 2 iptal nedeni |
| `assets/seed/instructors.csv` | 10 örnek instructor (şifre: `A1234567`) |

> **CSV import için Chrome öneriliyor.**
> `flutter run -d chrome` ile web üzerinde çalıştırırsan dosya seçici projenin ana dizinine direkt erişir. Emülatör veya fiziksel cihazda CSV import yapmak istersen `assets/seed/` içindeki dosyaların o cihazda mevcut olması gerekir.

> Bölümler eklenmeden öğrenci kayıt ekranındaki bölüm listesi boş gelir ve kayıt tamamlanamaz.
> Ret nedenleri eklenmeden instructor randevu reddedemez.

---

### Admin Şifresini Unutursan

İki seçenek:
1. Firebase Console → Authentication → kullanıcıyı bul → şifre sıfırla.
2. Yeni hesap oluştur → yukarıdaki manuel rol atama adımlarını tekrarla.

---

## 8. Instructor & Department CSV Import

Admin olarak giriş yaptıktan sonra CSV ile toplu ekleme yapabilirsin.

### Instructor CSV

**Admin → Öğretmenler → Bulk Import (yükleme ikonu)**

```
firstName,lastName,email,password,title,departmentId
Ahmet,Yılmaz,ahmet.yilmaz@campusknock.com,A1234567,Dr.,dept_computer_engineering
Fatma,Kaya,fatma.kaya@campusknock.com,A1234567,Prof. Dr.,dept_electrical_engineering
```

- `departmentId`: Firestore → `departments` koleksiyonundaki belge ID'si.
- Şifre kuralı: en az 8 karakter, 1 büyük harf, 1 rakam.
- Import ekranı geçersiz satırları kırmızıyla işaretler; yalnızca geçerli olanlar yüklenir.

### Department CSV

**Admin → Ayarlar → Bölümler → CSV Import**

```
id,name_tr,name_en
dept_computer_engineering,Bilgisayar Mühendisliği,Computer Engineering
dept_mathematics,Matematik,Mathematics
```

- `id`: Firestore'da belge ID'si olarak kullanılır, benzersiz olmalı.
- `name_tr` ve `name_en`: Türkçe ve İngilizce isimler.

---

## 9. Cloud Functions (Yalnızca Blaze Planı)

> **Push bildirimleri nasıl çalışır?**
> - **Spark:** Uygulama, her yeni bildirim oluştuğunda doğrudan **FCM HTTP v1 API**'ye istek atar. Bunun için service account credentials gerekir (aşağıda).
> - **Blaze:** `onNotificationCreated` Cloud Function Firestore'u izler ve push'u sunucu tarafında gönderir. Service account dosyasına gerek yoktur; daha güvenli ve daha izlenebilir bir yol — imkânın varsa Blaze'i kullan.

### ENABLE_CLOUD_FUNCTIONS=false (Spark)

| Özellik | Durum |
|---|---|
| Manuel randevu onay/red | ✅ Çalışır |
| Uygulama içi bildirimler (zil ikonu) | ✅ Çalışır |
| Push bildirimleri (mobil) | ✅ Aşağıdaki service account kurulumu ile çalışır |
| Süresi geçmiş randevuları otomatik reddet | ❌ Çalışmaz |
| Süresi dolmuş Zoom toplantılarını otomatik kapat | ❌ Çalışmaz |

#### Service Account Kurulumu (Spark — Push için)

**1. Service account anahtarını oluştur**

Firebase Console → **Project Settings** → **Service accounts** sekmesi → **Generate new private key** → JSON'u indir.

**2. Dosyayı projeye ekle**

İndirilen JSON'u `assets/service_account.json` olarak kaydet. Dosya yapısı örneği için `assets/service_account.example.json` referans.

> Bu dosya private key içerir. Proje `.gitignore`'ı bu dosyayı zaten dışarıda tutar — bu şekilde kalmasına dikkat et.

Bu dosya olmadan uygulama çalışmaya devam eder; yalnızca push bildirimleri sessizce durur.

#### iOS Push Bildirimleri — APNs Kurulumu

iOS cihazlarda push bildirimleri alabilmek için Firebase'e bir APNs Authentication Key yüklemen gerekir.

**APNs Authentication Key oluşturma:**

1. [Apple Developer](https://developer.apple.com) → **Certificates, Identifiers & Profiles** → **Keys**.
2. **+** → Key Name gir → **Apple Push Notifications service (APNs)** kutusunu işaretle → **Continue** → **Register** → **.p8** dosyasını indir.

**Firebase'e yükleme:**

Firebase Console → **Project Settings** → **Cloud Messaging** → **Apple app configuration** → **Upload** → `.p8` dosyasını seç → Key ID ve Team ID'yi gir → **Upload**.

> Apple Developer hesabın yoksa bu adımı atla. Uygulama çalışmaya devam eder; yalnızca iOS push bildirimleri iletilmez.

### ENABLE_CLOUD_FUNCTIONS=true (Blaze)

Önce `functions/.env` dosyasını oluştur:

```bash
cp functions/.env.example functions/.env
```

Ardından Functions'ı dağıt:

```bash
cd functions
npm install
npm run build
npm run deploy
```

Dağıtılan altı fonksiyon:

| Fonksiyon | Tetikleyici | Ne yapar |
|---|---|---|
| `onNotificationCreated` | Firestore: `notifications/{id}` create | FCM push gönderir + geçersiz token'ları temizler |
| `onFcmTokenAdded` | Firestore: `users/{uid}` update | Yeni eklenen FCM token'ı, hâlâ tutan diğer kullanıcılardan siler |
| `onDepartmentDeleted` | Firestore: `departments/{id}` delete | Silinen bölüme bağlı instructor/student kayıtlarında `departmentId` alanını null yapar |
| `expireUnansweredAppointments` | Scheduled, her 15 dk | Yanıt süresi dolmuş pending randevuları reddeder |
| `endExpiredZoomMeetings` | Scheduled, her 5 dk | Süresi geçmiş Zoom toplantılarını kapatır/siler |
| `sendAppointmentReminders` | Scheduled, her 15 dk | Randevu öncesi hatırlatıcı bildirim gönderir |

---

## 10. Zoom Entegrasyonu (İsteğe Bağlı)

Zoom credentials `.env`'de **boş bırakılırsa** uygulama normal çalışır; yalnızca Zoom linki oluşturulmaz.

### Zoom olmadan

- Randevular onaylanır/reddedilir.
- Bildirimler gönderilir (Blaze).
- Randevu detayında Zoom linki gösterilmez.

### Zoom ile

- Randevu onaylandığında otomatik Zoom toplantısı oluşturulur.
- Öğrenci ve öğretmene randevu detayında join linki gösterilir.
- Toplantı süresi dolduğunda Cloud Function otomatik kapatır (*yalnızca Blaze*).

### Zoom Server-to-Server OAuth Alma

1. [marketplace.zoom.us](https://marketplace.zoom.us) → **Develop** → **Build App** → **Server-to-Server OAuth**.
2. App oluştur → **Account ID**, **Client ID**, **Client Secret** kopyala → `.env`'e yapıştır.
3. Gerekli scope'lar: `meeting:write:admin`, `meeting:delete:admin`.

Blaze için bu üç değeri `functions/.env`'e de kopyala; böylece `endExpiredZoomMeetings` Zoom API'yi çağırabilir.

---

## 11. Uygulamayı Çalıştır

```bash
flutter run
```

Test:

```bash
flutter test test/unit/
flutter analyze
```

---

## Özet — Spark

```
1.  git clone + flutter pub get + dart run build_runner build
2.  Firebase Console: proje oluştur, Auth + Firestore enable et
3.  firebase login && flutterfire configure
4.  firebase deploy --only firestore:rules,firestore:indexes
5.  cp .env.example .env          → değerleri doldur
6.  Firebase Console → Service Accounts → Generate key → assets/service_account.json olarak kaydet
7.  (iOS) APNs key oluştur → Firebase Console → Cloud Messaging → Apple app configuration → Yükle
8.  (Yalnızca Web) cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js → firebase_options.dart'tan web config'ini doldur
9.  flutter run                   → Sign Up ile ilk hesabı oluştur
10. Firestore'dan o kullanıcıyı   role = "admin" yap
11. Admin paneli: bölüm, ret nedeni ve instructor ekle
12. Öğrenci hesabı oluştur, sistemi test et
```

## Özet — Blaze

```
1-4. Spark ile aynı
5.   Firebase Console → Upgrade to Blaze
6.   cp .env.example .env         → değerleri doldur, ENABLE_CLOUD_FUNCTIONS=true, FCM_VAPID_KEY=<değer>
7.   cp functions/.env.example functions/.env   → değerleri doldur (Zoom için gerekli)
8.   cd functions && npm install && npm run build && npm run deploy
9.   (iOS) APNs key oluştur → Firebase Console → Cloud Messaging → Apple app configuration → Yükle
10.  (Yalnızca Web) cp web/firebase-messaging-sw.example.js web/firebase-messaging-sw.js → firebase_options.dart'tan web config'ini doldur
11.  flutter run                  → Sign Up ile ilk hesabı oluştur
12.  Firestore'dan o kullanıcıyı  role = "admin" yap
13.  Admin paneli: bölüm, ret nedeni ve instructor ekle
14.  Öğrenci hesabı oluştur, sistemi test et
15.  İsteğe bağlı: ZOOM_* değerlerini hem `.env` (kök, uygulama tarafı) hem `functions/.env` (`endExpiredZoomMeetings` için) dosyalarına doldur
```
