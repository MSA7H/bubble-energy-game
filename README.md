# مختبر طاقة الفقاعات | HydroBubble Energy Lab

لعبة محاكاة فيزيائية وبناء محطات طاقة (Physics Lab & Tycoon) مبنية بـ **Flutter** لنظامي **Android** و **Web**، تستكشف **9 تقنيات فيزيائية وهندسية مختلفة لتوليد الطاقة من الفقاعات داخل الماء**.

---

## أنواع توليد الطاقة من الفقاعات في الماء (9 تقنيات متكاملة)

| # | التقنية | الرمز | المبدأ الفيزيائي | المعادلة |
|---|---------|-------|-------------------|----------|
| 1 | **توربينات وحزام الطفو** (`Buoyancy Lift Turbine`) | `BLT-01` | قوة طفو أرخميدس تدير شفرات التوربين المغمور وحزام الرفع | `F_b = ρ · g · V` |
| 2 | **الأغشية الكهرضغطية** (`Piezoelectric Bubble Flags`) | `PBF-02` | أشرطة PVDF مرنة تهتز من اصطدام الفقاعات والدوامات وتنتج شحنة | `Q = d₃₃ · F_impact` |
| 3 | **أنابيب الاحتكاك النانوية** (`Triboelectric Bubble-TENG`) | `TNG-03` | احتكاك واجهة الهواء والماء داخل أنابيب PTFE يولد نبضات جهد عالية | `V_oc = σ · Δx / ε₀` |
| 4 | **مجمع صدمات التجويف** (`Cavitation Shock Harvester`) | `CAV-04` | انهيار الفقاعات بالضغط الصوتي يطلق موجات صدمة ونفاثات مجهرية | `P_max ∝ (R₀ / R_min)³` |
| 5 | **خلايا الضوء الصوتي — السونولومينسنس** (`Sonoluminescence Photonic Cell`) | `SNL-05` | التقاط ومضات الضوء الأزرق الناتجة عن الانهيار الصوتي الحراري للفقاعات | `E_photon = h · ν` |
| 6 | **دينامو الفقاعات الكهرومغناطيسي** (`MHD Ferrofluid Bubble Dynamo`) | `MHD-06` | إزاحة سائل موصّل ومغناطيسي عبر ملفات نحاسية بقانون فاراداي | `ℰ = -N · (dΦ_B / dt)` |
| 7 | **المبادل الحراري البخاري** (`Thermal-Vapor Seebeck Plates`) | `THS-07` | فقاعات بخار ساخنة تنقل الحرارة الكامنة لألواح كهرحرارية باردة بالسطح | `V = S · ΔT` |
| 8 | **قبة خلايا وقود الهيدروجين** (`H₂ & Bio-Gas Fuel Cell Dome`) | `H2F-08` | تجميع فقاعات الهيدروجين الصاعدة داخل قبة لتغذية خلية وقود نظيفة | `2H₂ + O₂ → 2H₂O + 572 kJ` |
| 9 | **قيثارة الرنين الصوتي** (`Minnaert Resonance Harp`) | `MNR-09` | تذبذب الفقاعات بتردد مينارت الطبيعي لبناء مضاعف رنين (`Combo ×1 → ×4`) | `f = (1/2πR)·√(3γP₀/ρ)` |

---

## أبرز المميزات

- **فيزياء فقاعات حية بـ 60 إطار/ثانية**: محاكاة لقوة الطفو، تمدد الفقاعة مع انخفاض الضغط (قانون بويل)، التمايل الجانبي، الدفع الموجّه باللمس أو السحب، ورسم حي لجميع المولدات التسعة داخل الحوض.
- **تحكم تفاعلي مباشر**:
  - **اضغط (Tap)** داخل الماء لإطلاق دفعة فقاعات مضغوطة.
  - **اسحب (Drag)** لصنع تيار مائي موجّه يدفع الفقاعات نحو المولدات الأعلى إنتاجاً.
  - **نبضة التجويف الفائق (Ultrasonic Pulse ×3)**: مهارة نشطة تُشحن بالتفاعل وتفجّر موجة صوتية مضاعفة عبر الحوض.
- **5 تآزرات فيزيائية (Physics Synergies)**: مثل *الانهيار الضوئي الفائق* (التجويف + السونولومينسنس)، *تيار الحمل الحراري* (البخار + الطفو)، *التحليل الكهربائي الذاتي* (TENG + الهيدروجين)، و*السيمفونية الهيدروصوتية*.
- **5 مراحل ومفاعلات مائية متدرجة**: من *المختبر الزجاجي* وحتى *المفاعل المحيطي الفائق (12 ATM)*.
- **موسوعة فيزيائية مدمجة** بالعربية والإنجليزية (RTL/LTR) مع حفظ تلقائي للتقدم عبر `shared_preferences`.

---

## التشغيل والبناء (Android & Web)

```bash
flutter pub get

# تشغيل على الويب (Chrome)
flutter run -d chrome

# تشغيل على أندرويد
flutter run -d android

# بناء نسخة إنتاج للويب
flutter build web --release

# بناء ملف APK للأندرويد
flutter build apk --release

# تشغيل الاختبارات والتحليل الثابت
flutter analyze
flutter test
```

## البنية المعمارية

```text
lib/
├── main.dart
├── data/
│   ├── repositories/game_progress_repository.dart
│   └── services/local_storage_service.dart
├── domain/
│   ├── models/        # BubbleEnergyType (9 specs), BubbleParticle, EnergyEffect, LabStage, SynergyBonus, GameSnapshot
│   └── simulation/    # BubblePhysicsEngine (Pure Dart fluid & energy simulation)
└── ui/
    ├── core/          # Oceanic AppTheme, Bilingual AppStrings, EnergyFormatter
    └── features/lab/
        ├── view_models/bubble_lab_view_model.dart
        └── views/     # Adaptive BubbleLabScreen + HydroTankCanvas + GeneratorDeck + Stage & Encyclopedia sheets
```
