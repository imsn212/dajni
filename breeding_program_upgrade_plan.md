# خطة تطوير برنامج التربية (Breeding Program) - Poultry Management

## 1. تحليل الوضع الحالي

### البنية الحالية
- **ملفات JSON السلالات** (6 سلالات): كل ملف يحتوي على 45 يوم بيانات مرجعية مثالية.
- **Models**: `BreedData`, `DayCare`, `VentilationInfo`, `MedicationRecommendation`.
- **Database**: `SharedPreferences` تخزن بيانات الدورة (سلالة، عدد، تاريخ) + سجلات يومية (نافق، علف، وزن، حرارة، رطوبة، أدوية).
- **UI**: `DayCareDetailsPage` تعرض بيانات اليوم الثابتة + قسم `ExpansionTile` مخفي لإدخال البيانات الفعلية.

### المشكلة الأساسية
التجربة **معلوماتية (Passive)** وليست **تشغيلية تفاعلية (Active)**:
- المستخدم يشوف أرقام مثالية بس مفيش مقارنة مع الواقع.
- إدخال البيانات مخفي جوه `ExpansionTile` → التفاعل ضعيف.
- مفيش تنبيهات أو مؤشرات أداء ملونة.
- مفيش حقل إدخال للمياه بالرغم من أنها موجودة في JSON.
- الأدوية بتُضاف يدوياً بدون اقتراح من قائمة الأدوية الموجودة في JSON.

---

## 2. الأهداف

1. **شاشة يوم تفاعلية**: لما يدخل على أي يوم، يشوف مقارنة فورية بين "المفروض" و"الفعلي".
2. **إدخال ذكي**: حقول واضحة للعلف، المياه، النافق، الوزن، الحرارة، الرطوبة، الأدوية.
3. **مؤشرات أداء ملونة**: أخضر (ممتاز)، أصفر (تحذير)، أحمر (خطر).
4. **اقتراح أدوية ذكي**: toggle "هل نزلت أدوية؟" + قائمة منسدلة بالأدوية المقترحة من JSON + إضافة يدوية.
5. **حفظ تلقائي**: كل إدخال يتسجل ويتحفظ.

---

## 3. التعديلات المطلوبة

### 3.1 تطوير ملفات JSON (6 ملفات)

لكل يوم في كل سلالة، نضيف الحقول التالية:

```json
{
  "day": 1,
  "feed_amount_per_bird": 13,
  "feed_type": "بادي (23%)",
  "water_amount_per_bird": 23.4,
  "temperature_celsius": 33.0,
  "humidity_percentage": 60,
  
  "feed_tolerance_percentage": 10,
  "water_tolerance_percentage": 15,
  "weight_tolerance_percentage": 10,
  "temperature_tolerance_celsius": 1.5,
  "humidity_tolerance_percentage": 10,
  
  "ventilation": { ... },
  "lighting_hours": 23,
  "stocking_density_per_m2": 30,
  "vaccinations": "...",
  "expected_diseases": "...",
  "recommended_medications": [ ... ],
  "ideal_body_weight_grams": 56,
  "notes": "",
  "critical_warnings": "تأكد من توفر المياه النظيفة باستمرار خلال أول 24 ساعة."
}
```

**الحقول الجديدة:**
| الحقل | الوصف |
|-------|-------|
| `feed_tolerance_percentage` | نسبة التسامح المسموحة في العلف (±%) |
| `water_tolerance_percentage` | نسبة التسامح المسموحة في المياه (±%) |
| `weight_tolerance_percentage` | نسبة التسامح في الوزن (±%) |
| `temperature_tolerance_celsius` | فرق الحرارة المسموح (±°C) |
| `humidity_tolerance_percentage` | نسبة التسامح في الرطوبة (±%) |
| `critical_warnings` | تحذيرات حرجة لليوم ده |

### 3.2 تحديث Models

#### `day_care.dart`
إضافة الحقول الجديدة لـ `DayCare`:
- `feedTolerancePercentage`
- `waterTolerancePercentage`
- `weightTolerancePercentage`
- `temperatureToleranceCelsius`
- `humidityTolerancePercentage`
- `criticalWarnings`

إضافة ميثود مساعدة:
```dart
// تقييم حالة العلف الفعلي
FeedStatus evaluateFeed(double actualFeedKg, int birdsCount) { ... }

// تقييم حالة المياه الفعلية
WaterStatus evaluateWater(double actualWaterLiters, int birdsCount) { ... }

// تقييم حالة الوزن
WeightStatus evaluateWeight(double actualWeightGrams) { ... }
```

#### إنشاء enums جديدة:
```dart
enum MetricStatus { excellent, good, warning, danger }

class DayMetricComparison {
  final String metricName;      // اسم المؤشر
  final double idealValue;      // القيمة المثالية
  final double actualValue;     // القيمة الفعلية
  final double tolerance;       // نسبة/قيمة التسامح
  final MetricStatus status;    // الحالة
  final String message;         // رسالة للمستخدم
}
```

### 3.3 تحديث Database

تحديث `saveDailyLog` لتشمل:
```json
{
  "day": 5,
  "mortality": 2,
  "feed_actual_kg": 45.5,
  "water_actual_liters": 120.0,
  "weight_actual_grams": 115.0,
  "temp_actual": 32.0,
  "humidity_actual": 58.0,
  "meds": [...],
  "notes": "ملاحظات المستخدم",
  "date": "2025-01-15T08:30:00"
}
```

**تغييرات:**
- `feed` → `feed_actual_kg` (وحدات واضحة)
- إضافة `water_actual_liters`
- إضافة `notes` للمستخدم

### 3.4 إعادة تصميم UI (DayCareDetailsPage)

#### التصميم الجديد من الأعلى للأسفل:

**1. بطاقة الملخص العلوية (Summary Card)**
- العمر بالأيام
- اسم السلالة
- عدد الطيور الحالي (بعد طرح النافق)
- معدل النفوق اليومي والتراكمي

**2. بطاقة المؤشرات (KPIs)**
شبكة من 4 مؤشرات ملونة:
- العلف: 🟢/🟡/🔴 (مقارنة بالمثالي)
- المياه: 🟢/🟡/🔴
- الوزن: 🟢/🟡/🔴
- النافق: 🟢/🟡/🔴

**3. قسم الإدخال اليومي (بطاقة بارزة)**
- **العلف**: حقل إدخال (كجم) + يظهر بجانبه "المفروض: X كجم" + مؤشر لوني
- **المياه**: حقل إدخال (لتر) + "المفروض: Y لتر" + مؤشر لوني
- **النافق**: حقل إدخال (عدد) + "نسبة النفوق: Z%"
- **الوزن**: حقل إدخال (جم) + "المثالي: W جم" + مؤشر لوني
- **الحرارة الفعلية**: حقل + "المثالية: T°C" + مؤشر
- **الرطوبة الفعلية**: حقل + "المثالية: H%" + مؤشر

**4. قسم الأدوية (تفاعلي)**
- Toggle: "هل تم إعطاء أدوية/تحصينات اليوم؟"
- لو مفعل: قائمة منسدلة بالأدوية المقترحة من JSON
- زر "إضافة دواء يدوي"
- قائمة الأدوية المضافة مع إمكانية الحذف

**5. قسم البيانات المثالية (مرجعي)**
- التغذية والمياه (القيم النظرية)
- بيئة العنبر (حرارة، رطوبة، تهوية، إضاءة)
- التحصينات المقررة
- الأمراض المتوقعة (من ملفات الأمراض)
- الأدوية المقترحة (من JSON)
- الوزن المثالي
- ملاحظات حرجة

**6. زر الحفظ**
- "حفظ بيانات اليوم" باللون الأخضر
- Snackbar تأكيد

### 3.5 التحسينات الإضافية

#### مقارنة ذكية:
```dart
// مثال: تقييم العلف
MetricStatus evaluateFeed(double actualKg, double idealPerBird, int birdsCount) {
  double idealTotalKg = (idealPerBird * birdsCount) / 1000;
  double deviation = ((actualKg - idealTotalKg) / idealTotalKg) * 100;
  
  if (deviation.abs() <= 5) return MetricStatus.excellent;
  if (deviation.abs() <= 10) return MetricStatus.good;
  if (deviation.abs() <= 15) return MetricStatus.warning;
  return MetricStatus.danger;
}
```

#### رسائل مخصصة:
| الحالة | لون | رسالة العلف | رسالة المياه |
|--------|-----|-------------|--------------|
| excellent | 🟢 | "ممتاز! كمية العلف ضمن المعدل المثالي" | "ممتاز! استهلاك المياه طبيعي" |
| good | 🟢 | "جيد، كمية العلف مقبولة" | "جيد، استهلاك المياه مقبول" |
| warning | 🟡 | "تحذير: العلف أقل/أكثر من المطلوب بنسبة X%" | "تحذير: استهلاك المياه منخفض/مرتفع" |
| danger | 🔴 | "خطأ: انحراف كبير في كمية العلف! راجع التغذية" | "خطأ: مشكلة في استهلاك المياه!" |

---

## 4. جدول التنفيذ

### المرحلة 1: الأساس
- [x] كتابة الخطة
- [ ] تعديل ملفات JSON (إضافة tolerance + critical_warnings)
- [ ] تحديث Models (DayCare + enums جديدة)

### المرحلة 2: الباك إند
- [ ] تحديث Database (water_actual + notes + تحسين الهيكل)
- [ ] تحديث Controller (ميثود التقييم + المقارنة)

### المرحلة 3: الفرونت
- [ ] إعادة تصميم DayCareDetailsPage
- [ ] بطاقة المؤشرات KPIs
- [ ] قسم الإدخال اليومي المحسّن
- [ ] قسم الأدوية التفاعلي
- [ ] مقارنة فعلية vs مثالية

---

## 5. الملفات اللي هنشتغل عليها

| الملف | التعديل |
|-------|---------|
| `assets/poultry_management/*.json` (6 ملفات) | إضافة حقول tolerance + critical_warnings |
| `lib/pages/poultry_management/breeding_program/models/day_care.dart` | إضافة حقول + ميثود التقييم |
| `lib/pages/poultry_management/breeding_program/models/breed_data.dart` | لا يحتاج تعديل كبير |
| `lib/pages/poultry_management/breeding_program/database/poultry_management_database.dart` | تحديث saveDailyLog |
| `lib/pages/poultry_management/breeding_program/controllers/poultry_section_controller.dart` | إضافة ميثود التقييم |
| `lib/pages/poultry_management/breeding_program/day_care_details_page.dart` | إعادة تصميم كاملة |

---

*تم كتابة الخطة في: 2025-07-02*
*الهدف: تحويل التجربة من "معلوماتية ثابتة" إلى "تشغيلية تفاعلية مع مقارنة ذكية"*
