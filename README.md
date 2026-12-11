# ParkZone

Hatalı park durumlarında sürücülerin kişisel bilgilerini ifşa etmeden, plaka üzerinden anonim olarak iletişim kurmasını sağlayan **Flutter** mobil uygulama ve **Node.js (Express 5) + PostgreSQL** tabanlı tam kapsamlı proje.

---

## İçindekiler

- [Özellikler](#özellikler)
- [Proje Yapısı](#proje-yapısı)
- [Kurulum ve Çalıştırma](#kurulum-ve-çalıştırma)
- [Ortam Değişkenleri](#ortam-değişkenleri)
- [Veritabanı Şeması](#veritabanı-şeması)
- [API Dokümantasyonu](#api-dokümantasyonu)
  - [Sistem / Sağlık Kontrolü](#1-sistem--sağlık-kontrolü)
  - [Kimlik Doğrulama (`/api/auth`)](#2-kimlik-doğrulama-apiauth)
  - [Araç Yönetimi (`/api/vehicles`)](#3-araç-yönetimi-apivehicles)
  - [Anonim Bildirimler (`/api/notifications`)](#4-anonim-bildirimler-apinotifications)
- [Hata Kodları ve Genel Kurallar](#hata-kodları-ve-genel-kurallar)
- [Testler](#testler)

---

## Özellikler

- **Gizlilik Odaklı İletişim:** Araç plakası kontrolünde ve anonim bildirim gönderiminde/geçmişinde sürücülerin adı, soyadı, kullanıcı adı, e-posta adresi veya kullanıcı kimliği karşı tarafla kesinlikle paylaşılmaz.
- **Güvenli Kimlik Doğrulama:** Şifreler `bcryptjs` ile hashlenir; oturumlar JWT (`Authorization: Bearer <token>`) ile korunur.
- **Plaka Normalizasyonu:** Girilen plakalar (`" 34 abc-123 "`) otomatik olarak boşluk/tire temizlenip büyük harfe (`"34ABC123"`) çevrilir.
- **Transaction Desteği:** Kayıt sırasında opsiyonel olarak ilk araç plakası da girilirse kullanıcı ve araç kaydı tek veritabanı transaction'ı içinde oluşturulur.
- **Anti-Spam Koruması:** Kullanıcı kendi aracına bildirim gönderemez ve aynı araca 2 dakika içinde art arda bildirim atamaz (`429 Too Many Requests`).
- **Otomatik Şema Kurulumu:** Sunucu başlarken PostgreSQL bağlantısını doğrular ve `users`, `vehicles`, `notifications` tablolarını otomatik oluşturur.
- **Flutter Mobil Uygulama (`mobile/`):**
  - Kayıt, giriş, şifre sıfırlama ve yasal bilgilendirme ekranları
  - Araç ekleme/listeleme/silme ve plaka üzerinden sürücüye anonim ulaşma akışı
  - Gelen/giden bildirim geçmişi ve "Gördüm / Onayla" (`ACKNOWLEDGED`) durumu
  - `flutter_map`, `geolocator` ve `geocoding` ile park edilen konumu kaydetme ve haritada görüntüleme

---

## Proje Yapısı

```text
ParkZone/
├── docker-compose.yml                  # PostgreSQL 16 Docker servisi
├── README.md
├── mobile/                             # Flutter mobil uygulaması
│   ├── pubspec.yaml
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/                       # Tema, yardımcı fonksiyonlar ve ortak bileşenler
│   │   ├── models/                     # User, Vehicle, NotificationItem, ParkedSpot
│   │   ├── screens/                    # Auth, Home, Vehicles, Notifications, Parking, Settings
│   │   ├── services/                   # ApiClient, ApiConfig, AuthApi, VehicleApi, NotificationApi, StorageService
│   │   └── state/                      # AppState yönetimi
│   └── test/                           # Flutter birim ve widget testleri
└── backend/
    ├── .env                            # Yerel ortam değişkenleri (gitignored)
    ├── .env.example                    # Örnek ortam değişkenleri şablonu
    ├── api.rest                        # VS Code REST Client istek koleksiyonu
    ├── app.js                          # Express uygulaması ve sunucu giriş noktası
    ├── package.json
    ├── src/
    │   ├── config/
    │   │   ├── db.js                   # pg Pool, withTransaction ve initDatabase
    │   │   └── schema.sql              # PostgreSQL tablo ve indeks tanımları
    │   ├── middleware/
    │   │   └── authMiddleware.js       # JWT doğrulama ve kullanıcı formatlama
    │   ├── routes/
    │   │   ├── index.js                # /api alt yönlendiricisi ve /health
    │   │   ├── auth/authRoutes.js
    │   │   ├── vehicles/vehicleRoutes.js
    │   │   └── notifications/notificationRoutes.js
    │   └── utils/
    │       ├── formatters.js
    │       └── validation.js           # Plaka, e-posta, kullanıcı adı, UUID doğrulama
    └── tests/
        ├── validation.test.js          # Birim testleri
        └── api.integration.test.js     # PostgreSQL uçtan uca entegrasyon testi
```

---

## Kurulum ve Çalıştırma

### 1. Docker ile Başlatma (PostgreSQL + Backend + HTTPS Domain)

`backend/` dizininde:

**Yerel geliştirme (PostgreSQL + Backend):**
```bash
cd backend
docker compose up --build -d
```

**Canlı sunucu (`https://parkzone.keremdemirgun.com.tr` + otomatik SSL):**
DNS ayarlarından `parkzone.keremdemirgun.com.tr` için sunucu IP'nize **A kaydı** açtıktan sonra `prod` profilini başlatın:
```bash
cd backend
docker compose --profile prod up --build -d
```
Caddy (`backend/Caddyfile`) `80`/`443` portları üzerinden otomatik Let's Encrypt SSL sertifikası alır ve `https://parkzone.keremdemirgun.com.tr` trafiğini `backend:3000` konteynerine yönlendirir; PostgreSQL (`postgres:5432`) yalnızca iç Docker ağı ve `127.0.0.1` üzerinden erişilebilir kalır.

### 2. Backend Yerel Kurulum (Docker'sız Node.js)

```bash
cd backend
npm install
```

`backend/.env` dosyanızı `backend/.env.example` dosyasını referans alarak yapılandırın, ardından geliştirme sunucusunu başlatın:

```bash
npm run dev
```

Üretim modunda başlatmak için:

```bash
npm start
```

Sunucu varsayılan olarak `http://localhost:3000` adresinde dinler.

### 3. Mobil Uygulama (Flutter)

```bash
cd mobile
flutter pub get
flutter run
```

- Mobil uygulama varsayılan olarak `https://parkzone.keremdemirgun.com.tr` adresine bağlanır (`lib/services/api_config.dart`).
- Yerel backend ile test etmek için `--dart-define=API_BASE_URL=http://10.0.2.2:3000` (Android emülatör) veya `http://localhost:3000` parametresiyle çalıştırabilirsiniz.

---

## Ortam Değişkenleri

| Değişken | Zorunlu | Varsayılan | Açıklama |
| :--- | :---: | :--- | :--- |
| `PORT` | Hayır | `3000` | API sunucu portu |
| `DATABASE_URL` | Evet* | — | PostgreSQL bağlantı URL'i (`postgresql://user:pass@host:5432/db`) |
| `DB_HOST` | Evet* | `localhost` | `DATABASE_URL` yoksa PostgreSQL sunucu adresi |
| `DB_PORT` | Evet* | `5432` | `DATABASE_URL` yoksa PostgreSQL portu |
| `DB_NAME` | Evet* | `parkzone` | `DATABASE_URL` yoksa veritabanı adı |
| `DB_USER` | Evet* | `postgres` | `DATABASE_URL` yoksa veritabanı kullanıcısı |
| `DB_PASSWORD` | Evet* | — | `DATABASE_URL` yoksa veritabanı şifresi |
| `DATABASE_SSL` | Hayır | `false` | `true` ise SSL (`rejectUnauthorized: false`) etkinleştirir |
| `JWT_SECRET` | Evet | — | JWT imzalama gizli anahtarı |
| `JWT_EXPIRES_IN` | Hayır | `7d` | JWT geçerlilik süresi |
| `CORS_ORIGIN` | Hayır | `*` | İzin verilen CORS origin değeri |

\* `DATABASE_URL` veya `DB_*` değişkenlerinden biri tanımlı olmalıdır.

---

## Veritabanı Şeması

Şema tanımı [backend/src/config/schema.sql](backend/src/config/schema.sql) dosyasındadır:

- **`users`**: `id` (UUID PK), `username` (UNIQUE), `email` (UNIQUE), `password_hash`, `first_name`, `last_name`, `fcm_token`, `created_at`, `updated_at`
- **`vehicles`**: `id` (UUID PK), `user_id` (FK -> `users.id` CASCADE), `plate` (UNIQUE), `label`, `created_at`
- **`notifications`**: `id` (UUID PK), `sender_id` (FK -> `users.id` CASCADE), `vehicle_id` (FK -> `vehicles.id` CASCADE), `type`, `message`, `location_note`, `status`, `created_at`, `acknowledged_at`

---

## API Dokümantasyonu

- **Base URL:** `http://localhost:3000`
- **API Prefix:** `/api`
- **Content-Type:** `application/json`
- **Yetkilendirme:** Korumalı endpoint'lerde HTTP header olarak `Authorization: Bearer <JWT_TOKEN>` gönderilmelidir.

---

### 1. Sistem / Sağlık Kontrolü

#### `GET /`
Sunucunun çalışır durumda olduğunu gösterir.

- **Yetki:** Gerekmiyor
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "service": "ParkZone API",
  "status": "running",
  "health": "/api/health"
}
```

---

#### `GET /api/health`
API ve PostgreSQL veritabanı bağlantısını kontrol eder (`SELECT 1`).

- **Yetki:** Gerekmiyor
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "status": "ok",
  "database": "connected"
}
```
- **Hata Yanıtı (`500 Internal Server Error`):** Veritabanına erişilemediğinde döner.

---

### 2. Kimlik Doğrulama (`/api/auth`)

#### `POST /api/auth/register`
Yeni kullanıcı hesabı oluşturur. İsteğe bağlı olarak ilk araç plakasını da aynı transaction içinde kaydeder ve JWT döner.

- **Yetki:** Gerekmiyor
- **Request Body:**

| Alan | Tip | Zorunlu | Kurallar |
| :--- | :--- | :---: | :--- |
| `username` | `string` | Evet | 3–50 karakter; sadece harf, rakam, `.`, `_`, `-` |
| `email` | `string` | Evet | Geçerli e-posta formatı (küçük harfe çevrilir) |
| `password` | `string` | Evet | En az 6 karakter |
| `firstName` | `string` | Evet | Boş olamaz |
| `lastName` | `string` | Evet | Boş olamaz |
| `plate` | `string` | Hayır | Normalize edilmiş hali 5–12 karakter, harf ve rakam |
| `vehicleLabel` | `string` | Hayır | Araç açıklaması/etiketi |

- **Örnek İstek:**
```json
{
  "username": "kerem_parkzone",
  "email": "kerem@example.com",
  "password": "Password123!",
  "firstName": "Kerem",
  "lastName": "Demirgun",
  "plate": "34 abc 123",
  "vehicleLabel": "Gri Sedan"
}
```

- **Başarılı Yanıt (`201 Created`):**
```json
{
  "message": "Kayıt başarıyla tamamlandı.",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "kerem_parkzone",
    "email": "kerem@example.com",
    "firstName": "Kerem",
    "lastName": "Demirgun",
    "createdAt": "2026-11-27T18:50:00.000Z"
  },
  "vehicle": {
    "id": "7d444840-9dc0-11d1-b245-5ffdce74fad2",
    "plate": "34ABC123",
    "label": "Gri Sedan",
    "createdAt": "2026-11-27T18:50:00.000Z"
  }
}
```
*(Eğer `plate` gönderilmediyse `vehicle` alanı `null` döner.)*

- **Olası Hatalar:**
  - `400 Bad Request`: Eksik zorunlu alan, geçersiz e-posta/kullanıcı adı/plaka veya 6 karakterden kısa şifre
  - `409 Conflict`: Kullanıcı adı, e-posta veya plaka sistemde zaten kayıtlı

---

#### `POST /api/auth/login`
Kullanıcı adı veya e-posta adresi ile giriş yapar ve JWT döner.

- **Yetki:** Gerekmiyor
- **Request Body:**

| Alan | Tip | Zorunlu | Açıklama |
| :--- | :--- | :---: | :--- |
| `identifier` / `username` / `email` | `string` | Evet | Kullanıcı adı veya e-posta (`identifier`, `username` ya da `email` alanlarından biri) |
| `password` | `string` | Evet | Kullanıcı şifresi |

- **Örnek İstek:**
```json
{
  "username": "kerem_parkzone",
  "password": "Password123!"
}
```

- **Başarılı Yanıt (`200 OK`):**
```json
{
  "message": "Giriş başarılı.",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "kerem_parkzone",
    "email": "kerem@example.com",
    "firstName": "Kerem",
    "lastName": "Demirgun",
    "createdAt": "2026-11-27T18:50:00.000Z"
  }
}
```

- **Olası Hatalar:**
  - `400 Bad Request`: Kimlik bilgisi veya şifre eksik
  - `401 Unauthorized`: Kullanıcı adı/e-posta veya şifre hatalı

---

#### `GET /api/auth/me`
Giriş yapmış kullanıcının profil bilgilerini ve kayıtlı araçlarını döner.

- **Yetki:** `Bearer <token>`
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "username": "kerem_parkzone",
    "email": "kerem@example.com",
    "firstName": "Kerem",
    "lastName": "Demirgun",
    "createdAt": "2026-11-27T18:50:00.000Z"
  },
  "vehicles": [
    {
      "id": "7d444840-9dc0-11d1-b245-5ffdce74fad2",
      "plate": "34ABC123",
      "label": "Gri Sedan",
      "createdAt": "2026-11-27T18:50:00.000Z"
    }
  ]
}
```
- **Olası Hatalar:** `401 Unauthorized`

---

#### `PATCH /api/auth/fcm-token`
Mobil push bildirimleri için kullanıcının Firebase Cloud Messaging (`fcm_token`) bilgisini günceller.

- **Yetki:** `Bearer <token>`
- **Request Body:**
```json
{
  "fcmToken": "fcm_device_token_string"
}
```
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "message": "Bildirim token'ı güncellendi."
}
```
- **Olası Hatalar:**
  - `400 Bad Request`: `fcmToken` boş veya gönderilmemiş
  - `401 Unauthorized`: Token geçersiz/eksik

---

### 3. Araç Yönetimi (`/api/vehicles`)

> Bu gruptaki tüm endpoint'ler `Authorization: Bearer <token>` gerektirir.

#### `POST /api/vehicles/add`
Giriş yapmış kullanıcının hesabına yeni bir araç plakası ekler.

- **Request Body:**

| Alan | Tip | Zorunlu | Kurallar |
| :--- | :--- | :---: | :--- |
| `plate` | `string` | Evet | Boşluk/tire temizlendikten sonra 5–12 karakter, `[A-Z0-9]` |
| `label` | `string` | Hayır | En fazla 100 karakter |

- **Örnek İstek:**
```json
{
  "plate": "06 xyz 99",
  "label": "Siyah Hatchback"
}
```

- **Başarılı Yanıt (`201 Created`):**
```json
{
  "message": "Araç başarıyla eklendi.",
  "vehicle": {
    "id": "9f8c2a10-3b1e-4a7d-9f30-112233445566",
    "plate": "06XYZ99",
    "label": "Siyah Hatchback",
    "createdAt": "2026-11-27T18:55:00.000Z"
  }
}
```

- **Olası Hatalar:**
  - `400 Bad Request`: Geçersiz plaka veya 100 karakterden uzun etiket
  - `401 Unauthorized`: Yetkisiz erişim
  - `409 Conflict`: Plaka sistemde zaten kayıtlı

---

#### `GET /api/vehicles/my-vehicles`
Kullanıcının kendi araçlarını en yeniden eskiye sıralı şekilde listeler.

- **Başarılı Yanıt (`200 OK`):**
```json
{
  "vehicles": [
    {
      "id": "9f8c2a10-3b1e-4a7d-9f30-112233445566",
      "plate": "06XYZ99",
      "label": "Siyah Hatchback",
      "createdAt": "2026-11-27T18:55:00.000Z"
    }
  ]
}
```
- **Olası Hatalar:** `401 Unauthorized`

---

#### `GET /api/vehicles/check/:plate`
Bir plakanın sistemde kayıtlı olup olmadığını **araç sahibine ait hiçbir bilgiyi paylaşmadan** kontrol eder.

- **URL Parametresi:** `plate` (ör. `/api/vehicles/check/34ABC123`)
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "plate": "34ABC123",
  "registered": true
}
```
- **Olası Hatalar:**
  - `400 Bad Request`: Geçersiz plaka formatı
  - `401 Unauthorized`: Yetkisiz erişim

---

#### `DELETE /api/vehicles/:id`
Kullanıcıya ait belirtilen aracı siler. Yalnızca aracın sahibi silebilir.

- **URL Parametresi:** `id` (UUID formatında araç kimliği)
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "message": "Araç kaydı silindi.",
  "deletedId": "9f8c2a10-3b1e-4a7d-9f30-112233445566",
  "plate": "06XYZ99"
}
```
- **Olası Hatalar:**
  - `400 Bad Request`: Geçersiz UUID formatı
  - `401 Unauthorized`: Yetkisiz erişim
  - `404 Not Found`: Araç bulunamadı veya kullanıcıya ait değil

---

### 4. Anonim Bildirimler (`/api/notifications`)

> Bu gruptaki tüm endpoint'ler `Authorization: Bearer <token>` gerektirir.

#### `POST /api/notifications/send`
Belirtilen plakaya kayıtlı araç sahibine anonim park bildirimi gönderir. Yanıtta araç sahibine ait kişisel bilgi yer almaz.

- **Request Body:**

| Alan | Tip | Zorunlu | Açıklama |
| :--- | :--- | :---: | :--- |
| `plate` | `string` | Evet | Hedef aracın plakası (otomatik normalize edilir) |
| `type` | `string` | Hayır | Varsayılan: `BLOCKING`. İzin verilenler: `BLOCKING`, `WRONG_PARK`, `LIGHTS_ON`, `EMERGENCY`, `OTHER` |
| `message` | `string` | Hayır | En fazla 500 karakter. Boş bırakılırsa `type` için tanımlı varsayılan Türkçe mesaj kullanılır |
| `locationNote` | `string` | Hayır | En fazla 255 karakter (ör. `"A Blok otopark çıkışı"`) |

**Bildirim Tipleri ve Varsayılan Mesajlar:**
- `BLOCKING`: *"Aracınız çıkışımı engelliyor, lütfen müsait olduğunuzda hareket ettirir misiniz?"*
- `WRONG_PARK`: *"Aracınız hatalı park edilmiş görünüyor, kontrol edebilir misiniz?"*
- `LIGHTS_ON`: *"Aracınızın farları açık kalmış olabilir, bilginize."*
- `EMERGENCY`: *"Acil durum: Aracınızın bulunduğu alandan acilen çekilmesi gerekiyor."*
- `OTHER`: *"Aracınız hakkında bir bilgilendirme mesajınız var."*

- **Örnek İstek:**
```json
{
  "plate": "34ABC123",
  "type": "BLOCKING",
  "locationNote": "A Blok otopark çıkışı",
  "message": "Aracınız çıkışımı engelliyor, müsait olduğunuzda çekebilir misiniz?"
}
```

- **Başarılı Yanıt (`201 Created`):**
```json
{
  "message": "Anonim bildirim araç sahibine iletildi.",
  "notification": {
    "id": "b2c8e120-7c4d-4b2a-8b9a-001122334455",
    "direction": "sent",
    "plate": "34ABC123",
    "type": "BLOCKING",
    "message": "Aracınız çıkışımı engelliyor, müsait olduğunuzda çekebilir misiniz?",
    "locationNote": "A Blok otopark çıkışı",
    "status": "SENT",
    "createdAt": "2026-11-27T19:00:00.000Z",
    "acknowledgedAt": null
  }
}
```

- **Olası Hatalar:**
  - `400 Bad Request`: Geçersiz plaka, geçersiz bildirim tipi, mesaj/konum limiti aşımı veya kendi aracına bildirim gönderme denemesi
  - `401 Unauthorized`: Yetkisiz erişim
  - `404 Not Found`: Bu plakaya kayıtlı araç bulunamadı
  - `429 Too Many Requests`: Aynı kullanıcı aynı araca 2 dakika içinde tekrar bildirim göndermeye çalıştı

---

#### `GET /api/notifications/history`
Kullanıcının gönderdiği ve araçlarına gelen bildirimleri gizliliği koruyarak listeler.

- **Query Parametresi:**
  - `direction` (opsiyonel, varsayılan `all`): `all` | `sent` | `received`
- **Başarılı Yanıt (`200 OK`):**
```json
{
  "notifications": [
    {
      "id": "b2c8e120-7c4d-4b2a-8b9a-001122334455",
      "direction": "received",
      "plate": "34ABC123",
      "vehicleLabel": "Gri Sedan",
      "type": "BLOCKING",
      "message": "Aracınız çıkışımı engelliyor, müsait olduğunuzda çekebilir misiniz?",
      "locationNote": "A Blok otopark çıkışı",
      "status": "SENT",
      "createdAt": "2026-11-27T19:00:00.000Z",
      "acknowledgedAt": null
    }
  ],
  "sent": [],
  "received": [
    {
      "id": "b2c8e120-7c4d-4b2a-8b9a-001122334455",
      "direction": "received",
      "plate": "34ABC123",
      "vehicleLabel": "Gri Sedan",
      "type": "BLOCKING",
      "message": "Aracınız çıkışımı engelliyor, müsait olduğunuzda çekebilir misiniz?",
      "locationNote": "A Blok otopark çıkışı",
      "status": "SENT",
      "createdAt": "2026-11-27T19:00:00.000Z",
      "acknowledgedAt": null
    }
  ]
}
```
*(Not: `vehicleLabel` yalnızca kullanıcıya gelen `received` bildirimlerde döner; `sent` bildirimlerde hedef araç etiketi ve sahip bilgisi gizlenir.)*

- **Olası Hatalar:**
  - `400 Bad Request`: `direction` değeri `all`, `sent` veya `received` dışında
  - `401 Unauthorized`: Yetkisiz erişim

---

#### `PATCH /api/notifications/:id/status`
Aracına bildirim gelen kullanıcının bildirimi okundu veya onaylandı olarak işaretlemesini sağlar. Yalnızca ilgili aracın sahibi güncelleyebilir.

- **URL Parametresi:** `id` (UUID formatında bildirim kimliği)
- **Request Body:**

| Alan | Tip | Zorunlu | İzin Verilen Değerler |
| :--- | :--- | :---: | :--- |
| `status` | `string` | Evet | `READ` veya `ACKNOWLEDGED` |

- **Örnek İstek:**
```json
{
  "status": "ACKNOWLEDGED"
}
```

- **Başarılı Yanıt (`200 OK`):**
```json
{
  "message": "Bildirim durumu güncellendi.",
  "notification": {
    "id": "b2c8e120-7c4d-4b2a-8b9a-001122334455",
    "direction": "received",
    "plate": "34ABC123",
    "vehicleLabel": "Gri Sedan",
    "type": "BLOCKING",
    "message": "Aracınız çıkışımı engelliyor, müsait olduğunuzda çekebilir misiniz?",
    "locationNote": "A Blok otopark çıkışı",
    "status": "ACKNOWLEDGED",
    "createdAt": "2026-11-27T19:00:00.000Z",
    "acknowledgedAt": "2026-11-27T19:02:10.000Z"
  }
}
```

- **Olası Hatalar:**
  - `400 Bad Request`: Geçersiz UUID veya geçersiz `status` değeri
  - `401 Unauthorized`: Yetkisiz erişim
  - `404 Not Found`: Bildirim bulunamadı veya kullanıcının aracına ait değil

---

## Hata Kodları ve Genel Kurallar

Tüm hata yanıtları JSON formatında `{ "message": "..." }` döner.

| HTTP Kodu | Anlamı |
| :--- | :--- |
| `200` | İstek başarılı |
| `201` | Yeni kaynak oluşturuldu |
| `400` | Geçersiz istek gövdesi, eksik alan veya kural ihlali |
| `401` | Eksik/geçersiz JWT veya hatalı giriş bilgisi |
| `404` | Kaynak veya endpoint bulunamadı |
| `409` | Benzersizlik çakışması (e-posta, kullanıcı adı veya plaka zaten kayıtlı) |
| `429` | Kısa sürede tekrar bildirim gönderme sınırı (2 dakika) |
| `500` | Beklenmeyen sunucu veya veritabanı hatası |

---

## Testler

### Backend
`backend/` dizini içinde hem doğrulama birim testleri hem de gerçek PostgreSQL veritabanına karşı çalışan tam entegrasyon testleri bulunur:

```bash
cd backend
npm test
```

### Mobil (Flutter)
`mobile/` dizini içinde birim, durum yönetimi ve widget testleri (`api_client_and_state_test.dart`, `validators_test.dart`, `widget_test.dart`) bulunur:

```bash
cd mobile
flutter test
```

Ayrıca manuel API denemeleri için [backend/api.rest](backend/api.rest) dosyasını VS Code REST Client eklentisiyle kullanabilirsiniz.
