# مستلزمات شكري — تطبيق Flutter

تطبيق موبايل (أندرويد + آيفون) لإدارة تجارة **الهاند** و**العصايا**: موردين، تجار، وارد، صادر، مخزن، أرباح، تقارير، وإرسال على واتساب.

## التشغيل لأول مرة

لازم يكون Flutter متسطب (الإصدار 3.22 أو أحدث).

```bash
cd shokry
flutter create --org com.shokry --project-name shokry_supplies --platforms android,ios .
flutter pub get
flutter run
```

الأمر `flutter create .` بيضيف ملفات أندرويد وآيفون من غير ما يمسح الكود اللي في `lib/`.

### واتساب على الآيفون
في `ios/Runner/Info.plist` ضيف:
```xml
<key>LSApplicationQueriesSchemes</key>
<array><string>whatsapp</string><string>https</string></array>
```

### واتساب على أندرويد 11+
في `android/app/src/main/AndroidManifest.xml` جوه `<manifest>`:
```xml
<queries>
  <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="https" /></intent>
</queries>
```

### بناء نسخة للتسطيب
```bash
flutter build apk --release      # أندرويد
flutter build ipa                # آيفون (محتاج ماك + حساب Apple Developer)
```

## هيكل المشروع

```
lib/
  main.dart                    بداية التطبيق (عربي RTL + Hive + Riverpod)
  app/theme.dart               الألوان (ذهبي + كحلي) والثيم Material 3
  core/constants.dart          طرق الدفع والوحدات (كرتونة/علبة/قطعة)
  core/format.dart             تنسيق الفلوس والتواريخ وأرقام الواتساب
  data/models/models.dart      مورد، تاجر، صنف، شراء، بيع
  data/db/hive_db.dart         قاعدة البيانات المحلية + الأصناف الافتراضية
  state/providers.dart         Riverpod: البيانات + حساب المخزن ومتوسط التكلفة
  services/report_service.dart التقارير (إجمالي وتفصيلي)
  services/whatsapp_service.dart نصوص الواتساب وفتحه
  ui/screens/                  الرئيسية، المبيعات، المشتريات، الحسابات، التقارير، الأصناف
  ui/forms/                    فورم البيع، فورم الشراء، إضافة تاجر/مورد
  ui/widgets/                  الكروت والعناصر المشتركة
```

## طريقة الحساب

- **الهاند**: الكرتونة = 120 قطعة = 20 علبة (العلبة 6) — تكلفة الكرتونة 25,000.
- **العصايا**: الكرتونة = 144 قطعة = 36 علبة (العلبة 4) — تكلفة الكرتونة 25,000.
- المخزن بيتحسب بالقطعة، ويتعرض «2 كرتونة + 3 علبة + 1 قطعة».
- **تكلفة القطعة** = إجمالي المشتريات ÷ عدد القطع اللي اتشرت (متوسط مرجّح).
- كل بيعة بتحفظ تكلفتها وقت البيع، و**الربح** = سعر البيع − التكلفة.
- التاريخ والوقت بيتسجلوا أوتوماتيك.
