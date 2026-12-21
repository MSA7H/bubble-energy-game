/// Bilingual Arabic (RTL default) and English (LTR) copy for HydroBubble Energy Lab.
class AppStrings {
  const AppStrings({required this.isArabic});

  final bool isArabic;

  String get appTitle =>
      isArabic ? 'مختبر طاقة الفقاعات' : 'HydroBubble Energy Lab';
  String get appSubtitle => isArabic
      ? '9 تقنيات لتوليد الطاقة من الفقاعات في الماء'
      : '9 Bubble-in-Water Energy Technologies';

  String get energyLabel => isArabic ? 'الطاقة المخزنة' : 'Stored Energy';
  String get powerOutputLabel => isArabic ? 'القدرة اللحظية' : 'Live Power';
  String get resonanceLabel => isArabic ? 'رنين' : 'Resonance';
  String get bubblesCountLabel => isArabic ? 'الفقاعات' : 'Bubbles';

  String get tabGenerators => isArabic ? 'المولدات (9)' : 'Generators (9)';
  String get tabNozzles => isArabic ? 'الفوهات والغازات' : 'Nozzles & Gas';
  String get tabSynergies => isArabic ? 'التآزر' : 'Synergies';

  String get stagesButton => isArabic ? 'المراحل' : 'Stages';
  String get encyclopediaButton => isArabic ? 'الموسوعة' : 'Physics Guide';
  String get resetButton => isArabic ? 'إعادة ضبط' : 'Reset';

  String get tapDragHint => isArabic
      ? 'اضغط لإطلاق فقاعات • اسحب لتوجيه التيار نحو المولدات'
      : 'Tap to inject bubbles • Drag to steer water currents';

  String get ultrasonicReady =>
      isArabic ? 'نبضة التجويف الفائق ×3' : 'Ultrasonic Pulse ×3';
  String get ultrasonicCharging =>
      isArabic ? 'شحن النبضة الصوتية' : 'Charging Pulse';
  String ultrasonicActive(int secs) =>
      isArabic ? 'طاقة فائقة ×3 ($secsث)' : 'OVERDRIVE ×3 (${secs}s)';

  String get unlockLabel => isArabic ? 'تفعيل' : 'Unlock';
  String get upgradeLabel => isArabic ? 'ترقية' : 'Upgrade';
  String levelLabel(int level) => isArabic ? 'مستوى $level' : 'Lv $level';
  String requiresStage(int stageNum) =>
      isArabic ? 'يتطلب المرحلة $stageNum' : 'Needs Stage $stageNum';

  String get perHitLabel => isArabic ? 'لكل فقاعة' : 'per bubble';
  String get passiveLabel => isArabic ? 'تدفق مستمر' : 'steady';
  String get producedLabel => isArabic ? 'الإنتاج الكلي' : 'Produced';

  String get spargerTitle =>
      isArabic ? 'موزّع الفقاعات التلقائي (Sparger)' : 'Auto Bubble Sparger';
  String get spargerDesc => isArabic
      ? 'يزيد عدد الفقاعات المنطلقة تلقائياً من قاع الحوض في الثانية.'
      : 'Increases automatic floor diffuser bubble injection rate.';

  String get nozzleTitle =>
      isArabic ? 'فوهة الضغط التفاعلي (Jet Nozzle)' : 'Interactive Jet Nozzle';
  String get nozzleDesc => isArabic
      ? 'يزيد عدد وحجم وطاقة الفقاعات عند الضغط أو السحب داخل الماء.'
      : 'Boosts burst size, bubble radius, and bonus energy from taps & drags.';

  String get smartGasTitle =>
      isArabic ? 'حاقن الغازات الذكية (Smart Gas)' : 'Smart Gas Injector';
  String get smartGasDesc => isArabic
      ? 'يضخ فقاعات تخصصية (بخار ساخن، هيدروجين H₂، سائل مغناطيسي، وفقاعات رنين) بمكافأة ×1.75.'
      : 'Injects specialized Vapor, H₂, Ferro, and Resonant bubbles for ×1.75 generator bonuses.';

  String get activeSynergiesTitle =>
      isArabic ? 'تآزرات فيزيائية نشطة' : 'Active Physics Synergies';
  String get noSynergiesHint => isArabic
      ? 'فعّل مولدات متكاملة (مثل الطفو + الكهرضغطي، أو التجويف + الضوء الصوتي) لفتح مضاعفات التآزر الفيزيائي!'
      : 'Unlock complementary generators (e.g. Buoyancy + Piezo, or Cavitation + Sonoluminescence) to trigger physics synergies!';

  String get stagesSheetTitle =>
      isArabic ? 'المفاعلات والمراحل المائية (5)' : 'Hydro Lab Chambers (5)';
  String get stagesSheetSubtitle => isArabic
      ? 'كل مرحلة تغيّر الضغط والحرارة والملوحة وتفتح تقنيات جديدة.'
      : 'Each chamber transforms pressure, temperature & salinity while multiplying output.';
  String get activeStageBadge => isArabic ? 'نشط الآن' : 'Active';
  String get selectStageLabel => isArabic ? 'تبديل' : 'Switch';
  String get lockedStageLabel => isArabic ? 'مقفل' : 'Locked';

  String get encyclopediaTitle => isArabic
      ? 'موسوعة فيزياء توليد الطاقة بالفقاعات'
      : 'Bubble Energy Physics Encyclopedia';
  String get encyclopediaSubtitle => isArabic
      ? 'كيف تتحول فقاعة صغيرة داخل الماء إلى كهرباء عبر 9 ظواهر علمية حقيقية'
      : 'How rising underwater bubbles convert into electricity across 9 real physics mechanisms';
  String get physicsPrincipleLabel =>
      isArabic ? 'المبدأ الفيزيائي' : 'Physical Mechanism';
  String get realWorldLabel =>
      isArabic ? 'التطبيق الواقعي' : 'Real-World Research';

  String get resetDialogTitle =>
      isArabic ? 'إعادة ضبط المختبر؟' : 'Reset Lab Progress?';
  String get resetDialogBody => isArabic
      ? 'سيتم تصفير الطاقة وترقيات المولدات والبدء من المرحلة الأولى.'
      : 'This will reset stored energy, generator levels, and return to Stage 1.';
  String get cancelLabel => isArabic ? 'إلغاء' : 'Cancel';
  String get confirmResetLabel => isArabic ? 'نعم، ابدأ من جديد' : 'Reset Lab';

  String stageUnlockedToast(String stageName) =>
      isArabic ? 'تم فتح المرحلة: $stageName!' : 'Stage unlocked: $stageName!';
  String generatorUnlockedToast(String genName) =>
      isArabic ? 'تم تشغيل مولد: $genName!' : 'Activated: $genName!';
}
