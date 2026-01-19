# Maham Exhbo - بيانات العرض التجريبي

## نظرة عامة

يحتوي هذا الملف على معلومات حول البيانات التجريبية والصور الوهمية المستخدمة في تطبيق Maham Exhbo.

---

## الميزات الجديدة (New Features)

### 1. المواقع المميزة (Featured Listings)

تم إضافة ميزة إبراز المواقع المدفوعة:

- **الحقول الجديدة في ListingModel:**
  - `isFeatured`: هل الموقع مميز
  - `featuredPrice`: سعر الإبراز
  - `featuredUntil`: تاريخ انتهاء الإبراز
  - `rating`: تقييم الموقع
  - `viewsCount`: عدد المشاهدات
  - `bookingsCount`: عدد الحجوزات
  - `totalRevenue`: إجمالي الإيرادات
  - `occupancyRate`: معدل الإشغال

- **عرض المواقع المميزة:**
  - شريط تمرير مميز (Premium Carousel) في الصفحة الرئيسية
  - شارة "مميز" ذهبية على بطاقات المواقع
  - ظهور في المقدمة في نتائج البحث

### 2. لوحة تحكم المستثمر (Investor Dashboard)

تم إنشاء واجهات كاملة للمستثمر:

| الصفحة | المسار | الوصف |
|--------|--------|-------|
| لوحة التحكم | `/investor` | نظرة عامة على الإحصائيات والإجراءات السريعة |
| مواقعي | `/investor/listings` | إدارة المواقع مع فلاتر وإحصائيات |
| الإيرادات | `/investor/earnings` | تفاصيل الأرباح وطلبات السحب |

### 3. نظام التقييمات الداخلي

- تقييم المواقع (rating) من 0 إلى 5
- إحصائيات المشاهدات والحجوزات
- معدل الإشغال (occupancy rate)

---

## مسارات الواجهات الجديدة (Routes)

```
/investor                 → لوحة تحكم المستثمر
/investor/listings        → إدارة مواقع المستثمر
/investor/earnings        → الإيرادات وطلبات السحب
```

### الوصول للوحة المستثمر:
1. من صفحة الملف الشخصي (`/profile`)
2. اضغط على "لوحة تحكم المستثمر" (يظهر للمستثمرين فقط)

---

## روابط الصور المستخدمة

### صور الفعاليات (Events)

| الوصف | الرابط |
|-------|--------|
| مؤتمر | `https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800` |
| مهرجان | `https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800` |
| معرض | `https://images.unsplash.com/photo-1505236858219-8359eb29e329?w=800` |
| قاعة فعاليات | `https://images.unsplash.com/photo-1464366400600-7168b8af9bc3?w=800` |
| معرض تجاري | `https://images.unsplash.com/photo-1531058020387-3be344556be6?w=800` |

### صور المواقع/الأكشاك (Listings)

| الوصف | الرابط |
|-------|--------|
| متجر | `https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800` |
| تجزئة | `https://images.unsplash.com/photo-1528698827591-e19ccd7bc23d?w=800` |
| مطعم | `https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800` |
| محل | `https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=800` |
| فود كورت | `https://images.unsplash.com/photo-1604719312566-8912e9227c6a?w=800` |
| بوث | `https://images.unsplash.com/photo-1567521464027-f127ff144326?w=800` |

### صور المطاعم (Food Court)

| الوصف | الرابط |
|-------|--------|
| مطعم راقي | `https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800` |
| كافيه | `https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800` |
| أكشاك طعام | `https://images.unsplash.com/photo-1559329007-40df8a9345d8?w=800` |
| قهوة | `https://images.unsplash.com/photo-1466978913421-dad2ebd01d17?w=800` |

### صور التجزئة (Retail)

| الوصف | الرابط |
|-------|--------|
| ملابس | `https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=800` |
| تسوق | `https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=800` |
| واجهة متجر | `https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=800` |

---

## البيانات التجريبية

### الفعاليات المتاحة

1. **البوليفارد وورلد**
   - الحالة: نشطة
   - الموقع: الرياض
   - عدد المواقع: 250
   - عدد المناطق: 12

2. **البوليفارد سيتي**
   - الحالة: نشطة
   - الموقع: الرياض
   - عدد المواقع: 150
   - عدد المناطق: 8

3. **على خطاه**
   - الحالة: نشطة
   - الموقع: المدينة المنورة
   - عدد المواقع: 80
   - عدد المناطق: 5

4. **معرض الكتاب**
   - الحالة: قادمة
   - الموقع: الرياض
   - عدد المواقع: 200
   - عدد المناطق: 10

### أنواع المناطق

| النوع | الاسم العربي | اللون |
|-------|-------------|-------|
| `food_court` | منطقة المطاعم | #FF6B35 |
| `retail` | المنطقة التجارية | #4ECDC4 |
| `entertainment` | منطقة الترفيه | #9B59B6 |
| `services` | منطقة الخدمات | #3498DB |
| `main` | المنطقة الرئيسية | #2ECC71 |

### حالات الحجز

| الحالة | الاسم العربي | اللون |
|--------|-------------|-------|
| `pending` | قيد المراجعة | برتقالي |
| `approved` | تمت الموافقة | أزرق |
| `paid` | مدفوع | أخضر |
| `rejected` | مرفوض | أحمر |
| `cancelled` | ملغي | رمادي |
| `completed` | مكتمل | أخضر |

---

## تشغيل التطبيق مع البيانات التجريبية

### الخطوة 1: بدون Backend

التطبيق يعمل تلقائياً مع البيانات التجريبية عند عدم توفر Backend:

```bash
cd mobile
flutter run -d chrome
```

عند فشل الاتصال بـ API، يتم تحميل البيانات من `lib/data/mock/mock_data.dart` تلقائياً.

### الخطوة 2: مع Backend (اختياري)

لتشغيل Backend الكامل:

```bash
# في المجلد الرئيسي
docker-compose up -d

# انتظر حتى تصبح الخدمات جاهزة
docker-compose ps

# تشغيل التطبيق
cd mobile
flutter run -d chrome
```

---

## ملف البيانات التجريبية

المسار: `lib/data/mock/mock_data.dart`

### الدوال المتاحة

```dart
// جلب جميع الفعاليات
MockData.getEvents()

// جلب الفعاليات المميزة
MockData.getFeaturedEvents()

// جلب فعالية بالمعرف
MockData.getEventById(String eventId)

// جلب المناطق لفعالية
MockData.getZones(String eventId)

// جلب المواقع لمنطقة
MockData.getListings(String zoneId)

// جلب موقع بالمعرف
MockData.getListingById(String listingId)

// جلب الحجوزات
MockData.getBookings()
```

---

## تخصيص البيانات

### إضافة فعالية جديدة

```dart
EventModel(
  id: 'event-new',
  nameAr: 'اسم الفعالية بالعربي',
  nameEn: 'Event Name in English',
  descriptionAr: 'وصف الفعالية',
  startDate: DateTime(2024, 1, 1),
  endDate: DateTime(2024, 12, 31),
  status: 'active', // active, upcoming, completed
  location: 'الرياض',
  imageUrl: 'https://example.com/image.jpg',
  listingsCount: 100,
)
```

### إضافة موقع جديد

```dart
ListingModel(
  id: 'listing-new',
  zoneId: 'zone-1',
  unitNumber: 'U001',
  nameAr: 'اسم الموقع',
  basePrice: 5000.0,
  area: 25.0,
  status: 'available', // available, reserved, occupied
  images: ['https://example.com/image.jpg'],
  amenities: ['wifi', 'electricity', 'ac'],
)
```

---

## ملاحظات هامة

1. **الصور من Unsplash**: جميع الصور مجانية للاستخدام التجاري
2. **حجم الصور**: يتم تحميل الصور بعرض 800 بكسل للأداء الأمثل
3. **التخزين المؤقت**: الصور تُخزن مؤقتاً في الجهاز لتحسين الأداء
4. **الوضع التجريبي**: عند فشل API، يتم عرض شارة "(بيانات تجريبية)" في بعض الأماكن

---

## الدعم

للمساعدة أو الاستفسارات:
- راجع ملف `README.md` الرئيسي
- تحقق من logs في Flutter DevTools
