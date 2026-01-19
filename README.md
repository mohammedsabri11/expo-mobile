# Maham Exhbo - منصة تأجير المواقع في الفعاليات

منصة رقمية متخصصة لسوق تأجير المساحات التجارية قصيرة الأجل داخل الفعاليات الكبرى والمواقع الحيوية في الرياض.

## 🏗️ هيكل المشروع

```
maham-exhbo/
├── backend/                    # الخدمات المصغرة (NestJS)
│   ├── api-gateway/           # بوابة API
│   ├── auth-service/          # خدمة المصادقة
│   ├── listing-service/       # خدمة المواقع والفعاليات
│   ├── booking-service/       # خدمة الحجوزات
│   ├── payment-service/       # خدمة الدفع (Mock)
│   └── shared/                # مكتبة مشتركة
├── mobile/                     # تطبيق الجوال (Flutter)
├── admin/                      # لوحة الإدارة (Next.js)
├── database/                   # ملفات قاعدة البيانات
│   └── init/                  # SQL للتهيئة
└── docker-compose.yml
```

## 🛠️ المتطلبات

- Docker & Docker Compose
- Node.js 20+
- Flutter 3.16+
- npm أو yarn

## 🚀 التشغيل المحلي

### 1. تشغيل البنية التحتية (Docker)

```bash
# تشغيل قواعد البيانات والخدمات المساعدة
docker-compose up -d postgres redis rabbitmq minio
```

### 2. تشغيل خدمات Backend

```bash
# Auth Service
cd backend/auth-service
npm install
npm run start:dev

# Listing Service
cd backend/listing-service
npm install
npm run start:dev

# Booking Service
cd backend/booking-service
npm install
npm run start:dev

# Payment Service
cd backend/payment-service
npm install
npm run start:dev

# API Gateway
cd backend/api-gateway
npm install
npm run start:dev
```

### 3. تشغيل تطبيق Flutter

```bash
cd mobile
flutter pub get
flutter run
```

### 4. تشغيل لوحة الإدارة

```bash
cd admin
npm install
npm run dev
```

## 📍 المنافذ

| الخدمة | المنفذ |
|--------|--------|
| API Gateway | 3000 |
| Auth Service | 3001 |
| Listing Service | 3002 |
| Booking Service | 3003 |
| Payment Service | 3004 |
| Admin Dashboard | 3010 |
| PostgreSQL | 5432 |
| Redis | 6379 |
| RabbitMQ | 5672 / 15672 |
| MinIO | 9000 / 9001 |

## 🔐 بيانات الاختبار

### المستخدم الإداري
- البريد: `admin@mahamexhbo.sa`
- كلمة المرور: `Admin@123`

### مستثمر
- البريد: `investor@example.com`
- كلمة المرور: `Investor@123`

### مستأجر
- البريد: `tenant@example.com`
- كلمة المرور: `Tenant@123`

## 📚 API Endpoints الرئيسية

### المصادقة
- `POST /api/v1/auth/register` - تسجيل حساب جديد
- `POST /api/v1/auth/login` - تسجيل الدخول
- `POST /api/v1/auth/refresh` - تجديد التوكن
- `GET /api/v1/auth/profile` - الملف الشخصي

### الفعاليات
- `GET /api/v1/events` - قائمة الفعاليات
- `GET /api/v1/events/:id` - تفاصيل فعالية
- `GET /api/v1/events/:id/zones` - مناطق الفعالية

### المواقع
- `GET /api/v1/listings` - البحث عن مواقع
- `GET /api/v1/listings/:id` - تفاصيل موقع
- `POST /api/v1/listings` - إضافة موقع (مستثمر)

### الحجوزات
- `POST /api/v1/bookings/check-availability` - التحقق من التوفر
- `POST /api/v1/bookings` - إنشاء حجز
- `GET /api/v1/bookings/my` - حجوزاتي
- `PUT /api/v1/bookings/:id/respond` - قبول/رفض (مستثمر)

## 🔧 التقنيات المستخدمة

### Backend
- NestJS (Node.js)
- PostgreSQL + PostGIS
- Redis
- RabbitMQ
- MinIO (S3-compatible)
- JWT Authentication

### Mobile
- Flutter
- BLoC Pattern
- Dio HTTP Client
- Go Router

### Admin Dashboard
- Next.js 14
- React
- Tailwind CSS
- TypeScript

## 📄 الترخيص

جميع الحقوق محفوظة © 2024 Maham Exhbo
