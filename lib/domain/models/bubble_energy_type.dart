import 'package:material_ui/material_ui.dart';

/// All 9 physically grounded bubble-in-water energy generation technologies.
enum BubbleEnergyType {
  buoyancyTurbine,
  piezoelectricFlags,
  triboelectricTeng,
  cavitationShock,
  sonoluminescence,
  mhdDynamo,
  thermalSeebeck,
  hydrogenFuelCell,
  minnaertResonance,
}

/// Physical bubble species that interact uniquely with generators.
enum BubbleKind { air, vapor, hydrogen, ferro, resonant }

/// Complete scientific, visual, and gameplay specification for each generator.
class BubbleGeneratorSpec {
  const BubbleGeneratorSpec({
    required this.type,
    required this.order,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.taglineAr,
    required this.taglineEn,
    required this.scienceAr,
    required this.scienceEn,
    required this.realWorldAr,
    required this.realWorldEn,
    required this.formula,
    required this.baseCost,
    required this.costGrowth,
    required this.baseEnergyPerHit,
    required this.passiveOutputPerSec,
    required this.zoneX,
    required this.zoneY,
    required this.zoneRadius,
    required this.accentColor,
    required this.secondaryColor,
    required this.icon,
    required this.preferredBubbleKind,
    required this.minStageIndex,
  });

  final BubbleEnergyType type;
  final int order;
  final String code;
  final String nameAr;
  final String nameEn;
  final String taglineAr;
  final String taglineEn;
  final String scienceAr;
  final String scienceEn;
  final String realWorldAr;
  final String realWorldEn;
  final String formula;
  final double baseCost;
  final double costGrowth;
  final double baseEnergyPerHit;
  final double passiveOutputPerSec;

  /// Normalized position inside the tank (0..1 left-to-right, 0..1 top-to-bottom).
  final double zoneX;
  final double zoneY;
  final double zoneRadius;

  final Color accentColor;
  final Color secondaryColor;
  final IconData icon;
  final BubbleKind preferredBubbleKind;
  final int minStageIndex;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String tagline(bool isArabic) => isArabic ? taglineAr : taglineEn;
  String science(bool isArabic) => isArabic ? scienceAr : scienceEn;
  String realWorld(bool isArabic) => isArabic ? realWorldAr : realWorldEn;

  /// Cost to unlock (level 0 -> 1) or upgrade (level N -> N+1).
  double upgradeCost(int currentLevel) {
    if (currentLevel <= 0) return baseCost;
    return baseCost * _pow(costGrowth, currentLevel);
  }

  /// Energy produced per qualifying bubble interaction at a given level.
  double energyPerHit(int level) {
    if (level <= 0) return 0;
    return baseEnergyPerHit * (1.0 + (level - 1) * 0.62);
  }

  /// Baseline continuous background generation (e.g. steady ambient flow).
  double passiveWatts(int level) {
    if (level <= 0) return 0;
    return passiveOutputPerSec * level * (1.0 + (level - 1) * 0.12);
  }

  static double _pow(double base, int exp) {
    var result = 1.0;
    for (var i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}

/// Registry of all 9 expanded bubble-energy generation technologies.
class BubbleGeneratorCatalog {
  BubbleGeneratorCatalog._();

  static const List<BubbleGeneratorSpec> all = [
    BubbleGeneratorSpec(
      type: BubbleEnergyType.buoyancyTurbine,
      order: 1,
      code: 'BLT-01',
      nameAr: 'توربينات وحزام الطفو',
      nameEn: 'Buoyancy Lift Turbine',
      taglineAr: 'استغلال قوة طفو أرخميدس لتدوير التوربينات المغمورة',
      taglineEn: 'Archimedes lift driving submerged hydro-rotors',
      scienceAr: 'عند ضخ الفقاعات في قاع العمود المائي، يدفع فرق الكثافة بين الهواء والماء الفقاعة للأعلى بقوة أرخميدس، مما يُدير شفرات التوربينات ويرفع قواديس هوائية متصلة بمولد كهربائي.',
      scienceEn: 'Rising gas bubbles experience upward Archimedes buoyancy proportional to displaced water volume, rotating submerged turbine blades and lift-belt buckets coupled to an electric generator.',
      realWorldAr: 'تُستخدم مبادئ حزام الطفو وتيارات الفقاعات الصاعدة في أنظمة تخزين الطاقة الهوائية تحت الماء (UWCAES) وتوربينات الأعمدة الهوائية.',
      realWorldEn: 'Applied in Underwater Compressed Air Energy Storage (UWCAES) and air-lift hydro-kinetic columns.',
      formula: 'F_b = ρ · g · V',
      baseCost: 25,
      costGrowth: 1.52,
      baseEnergyPerHit: 4.5,
      passiveOutputPerSec: 1.2,
      zoneX: 0.21,
      zoneY: 0.62,
      zoneRadius: 0.115,
      accentColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF0EA5E9),
      icon: Icons.cyclone_rounded,
      preferredBubbleKind: BubbleKind.air,
      minStageIndex: 0,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.piezoelectricFlags,
      order: 2,
      code: 'PBF-02',
      nameAr: 'الأغشية الكهرضغطية',
      nameEn: 'Piezoelectric Bubble Flags',
      taglineAr: 'أشرطة PVDF مرنة تهتز من اصطدام الفقاعات وتنتج شحنة',
      taglineEn: 'Flexible PVDF ribbons harvesting bubble wake vibrations',
      scienceAr: 'أغشية بوليمرية كهرضغطية مرنة (PVDF) معلّقة داخل الماء؛ يؤدي صعود الفقاعات والدوامات الخلفية إلى ثني الأغشية بشكل متكرر، مما يحوّل الإجهاد الميكانيكي مباشرة إلى جهد كهربائي.',
      scienceEn: 'Flexible polyvinylidene fluoride (PVDF) flags deflect continuously under rising bubble impacts and vortex wakes, converting mechanical strain directly into electrical charge.',
      realWorldAr: 'تُختبر الأعلام الكهرضغطية المغمورة لتشغيل حساسات المحيطات والأجهزة المائية الذاتية بدون بطاريات.',
      realWorldEn: 'Researched for self-powered underwater ocean sensors and autonomous marine telemetry beacons.',
      formula: 'Q = d₃₃ · F_impact',
      baseCost: 65,
      costGrowth: 1.55,
      baseEnergyPerHit: 9.0,
      passiveOutputPerSec: 2.8,
      zoneX: 0.50,
      zoneY: 0.72,
      zoneRadius: 0.115,
      accentColor: Color(0xFF2DD4BF),
      secondaryColor: Color(0xFF14B8A6),
      icon: Icons.waves_rounded,
      preferredBubbleKind: BubbleKind.air,
      minStageIndex: 0,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.triboelectricTeng,
      order: 3,
      code: 'TNG-03',
      nameAr: 'أنابيب الاحتكاك النانوية (TENG)',
      nameEn: 'Triboelectric Bubble-TENG',
      taglineAr: 'توليد نبضات عالية الجهد من احتكاك واجهة الفقاعة والماء',
      taglineEn: 'High-voltage pulses from sliding gas–liquid–solid contact',
      scienceAr: 'أثناء انزلاق الفقاعات داخل أنابيب مطلية بمادة PTFE الكارهة للماء، ينكسر ويعاد تشكيل الطبقة الكهربائية المزدوجة على الجدار، فتتدفق الإلكترونات بين الأقطاب بنبضات جهد عالية.',
      scienceEn: 'As bubbles glide up hydrophobic PTFE-lined channels, the moving gas–water boundary modulates the electric double layer, driving high-voltage alternating pulses between outer electrodes.',
      realWorldAr: 'تُعد مولدات Bubble-TENG من أحدث ابتكارات حصاد الطاقة الزرقاء (Blue Energy) بفضل بساطتها وكفاءتها عند الترددات المنخفضة.',
      realWorldEn: 'A frontier Blue Energy nanogenerator technology prized for high voltage output even from slow, gentle fluid motion.',
      formula: 'V_oc = σ · Δx / ε₀',
      baseCost: 170,
      costGrowth: 1.58,
      baseEnergyPerHit: 18.0,
      passiveOutputPerSec: 6.0,
      zoneX: 0.80,
      zoneY: 0.62,
      zoneRadius: 0.115,
      accentColor: Color(0xFF22D3EE),
      secondaryColor: Color(0xFF06B6D4),
      icon: Icons.bolt_rounded,
      preferredBubbleKind: BubbleKind.air,
      minStageIndex: 0,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.cavitationShock,
      order: 4,
      code: 'CAV-04',
      nameAr: 'مجمع صدمات التجويف',
      nameEn: 'Cavitation Shock Harvester',
      taglineAr: 'انهيار الفقاعات بالضغط الصوتي لإطلاق نفاثات مجهرية هائلة',
      taglineEn: 'Controlled bubble implosion unleashing micro-jet shockwaves',
      scienceAr: 'تتعرض الفقاعات داخل البؤرة الفوق صوتية لتغير ضغط مفاجئ يجعلها تنهار بعنف نحو الداخل، فتطلق موجة صدمة ونفاثة مائية مجهرية عالية السرعة تضغط مستقبلات عالية القدرة.',
      scienceEn: 'Focused acoustic pressure cycles rapidly collapse bubbles inward, releasing shockwaves and focused liquid micro-jets that drive high-density impact transducers.',
      realWorldAr: 'يُدرس التجويف المتحكّم به في الهندسة الصوتية والمفاعلات الكيميائية فوق الصوتية لتكثيف الطاقة الموضعية.',
      realWorldEn: 'Studied in sonochemistry and acoustic power focusing where micro-scale energy concentration is extreme.',
      formula: 'P_max ∝ (R₀ / R_min)³',
      baseCost: 420,
      costGrowth: 1.60,
      baseEnergyPerHit: 36.0,
      passiveOutputPerSec: 12.5,
      zoneX: 0.34,
      zoneY: 0.44,
      zoneRadius: 0.115,
      accentColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFD97706),
      icon: Icons.flare_rounded,
      preferredBubbleKind: BubbleKind.air,
      minStageIndex: 0,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.sonoluminescence,
      order: 5,
      code: 'SNL-05',
      nameAr: 'خلايا الضوء الصوتي (السونولومينسنس)',
      nameEn: 'Sonoluminescence Photonic Cell',
      taglineAr: 'التقاط ومضات الضوء الأزرق المنبعثة من انهيار الفقاعة بالصوت',
      taglineEn:
          'Underwater photovoltaics capturing acoustic bubble star-flashes',
      scienceAr: 'عند انهيار فقاعة محاصرة بموجة صوتية متناغمة، ينضغط الغاز بداخلها لآلاف الدرجات المئوية للحظة خاطفة، مطلقاً ومضة ضوئية زرقاء ساطعة تلتقطها خلايا كهروضوئية مغمورة.',
      scienceEn: 'Harmonic acoustic collapse compresses gas inside a bubble adiabatically to thousands of Kelvin for picoseconds, emitting intense blue-white flashes captured by submerged photonic cells.',
      realWorldAr: 'السونولومينسنس ظاهرة فيزيائية حقيقية معروفة بلقب "نجم في جرة" وتُدرس في فيزياء البلازما والصوتيات غير الخطية.',
      realWorldEn: 'Known as "star in a jar", single-bubble sonoluminescence is a real nonlinear acoustics and plasma physics phenomenon.',
      formula: 'E_photon = h · ν (T > 5000 K)',
      baseCost: 980,
      costGrowth: 1.62,
      baseEnergyPerHit: 72.0,
      passiveOutputPerSec: 26.0,
      zoneX: 0.67,
      zoneY: 0.41,
      zoneRadius: 0.115,
      accentColor: Color(0xFF60A5FA),
      secondaryColor: Color(0xFF93C5FD),
      icon: Icons.auto_awesome_rounded,
      preferredBubbleKind: BubbleKind.resonant,
      minStageIndex: 0,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.mhdDynamo,
      order: 6,
      code: 'MHD-06',
      nameAr: 'دينامو الفقاعات الكهرومغناطيسي',
      nameEn: 'MHD Ferrofluid Bubble Dynamo',
      taglineAr: 'إزاحة سائل موصّل ومغناطيسي عبر ملفات نحاسية بقانون فاراداي',
      taglineEn: 'Bubbles displacing ferrofluid slugs through copper coils',
      scienceAr: 'تعمل الفقاعات الصاعدة كمكابس طبيعية تدفع سائلًا مغناطيسيًا أو مالحًا عالي التوصيل داخل ملفات نحاسية، فيتغير التدفق المغناطيسي بسرعة ويُولّد تيارًا كهربائيًا حثيًا وفق قانون فاراداي.',
      scienceEn: 'Rising bubbles act as frictionless pistons pushing conductive saline or ferrofluid columns through copper induction coils, inducing electric current via Faraday’s law.',
      realWorldAr: 'تُستخدم أنظمة MHD الثنائية الطور (غاز + سائل موصل) في أبحاث المولدات المباشرة بدون أجزاء ميكانيكية متحركة.',
      realWorldEn: 'Two-phase liquid-metal and ferrofluid MHD generators are researched for solid-state energy conversion with zero moving gears.',
      formula: 'ℰ = -N · (dΦ_B / dt)',
      baseCost: 2200,
      costGrowth: 1.64,
      baseEnergyPerHit: 135.0,
      passiveOutputPerSec: 52.0,
      zoneX: 0.20,
      zoneY: 0.30,
      zoneRadius: 0.115,
      accentColor: Color(0xFFFB923C),
      secondaryColor: Color(0xFFEA580C),
      icon: Icons.all_inclusive_rounded,
      preferredBubbleKind: BubbleKind.ferro,
      minStageIndex: 1,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.thermalSeebeck,
      order: 7,
      code: 'THS-07',
      nameAr: 'المبادل الحراري البخاري (Seebeck)',
      nameEn: 'Thermal-Vapor Seebeck Plates',
      taglineAr: 'فقاعات بخار ساخنة تنقل الحرارة لألواح كهرحرارية باردة بالسطح',
      taglineEn:
          'Hot rising vapor bubbles powering cool surface thermoelectric fins',
      scienceAr: 'تسخين القاع يولّد فقاعات بخار ساخنة تصعد بسرعة نحو ألواح كهرحرارية باردة قرب السطح، فيُنتج فرق درجة الحرارة وتكاثف البخار تياراً كهربائياً عبر تأثير سيبك (Seebeck Effect).',
      scienceEn: 'Bottom heating nucleates hot vapor bubbles that rapidly transport latent heat to cool top thermoelectric plates, converting the thermal gradient ΔT directly into voltage via the Seebeck effect.',
      realWorldAr: 'تُستخدم دورات الغليان الفقاعي وتأثير سيبك في استعادة الحرارة المهدرة ومحطات الطاقة الحرارية المحيطية (OTEC).',
      realWorldEn: 'Used in waste-heat recovery thermosiphons and Ocean Thermal Energy Conversion (OTEC) demonstrators.',
      formula: 'V = S · ΔT  (Q_lat = m·L_v)',
      baseCost: 4800,
      costGrowth: 1.66,
      baseEnergyPerHit: 240.0,
      passiveOutputPerSec: 98.0,
      zoneX: 0.50,
      zoneY: 0.18,
      zoneRadius: 0.12,
      accentColor: Color(0xFFF43F5E),
      secondaryColor: Color(0xFFFB7185),
      icon: Icons.local_fire_department_rounded,
      preferredBubbleKind: BubbleKind.vapor,
      minStageIndex: 1,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.hydrogenFuelCell,
      order: 8,
      code: 'H2F-08',
      nameAr: 'قبة خلايا وقود الهيدروجين (H₂)',
      nameEn: 'H₂ & Bio-Gas Fuel Cell Dome',
      taglineAr: 'تجميع فقاعات الهيدروجين الصاعدة لتغذية خلية وقود نظيفة',
      taglineEn:
          'Surface dome harvesting rising H₂ bubbles for a PEM fuel cell',
      scienceAr: 'تتجمع فقاعات غاز الهيدروجين (H₂) والغاز الحيوي الصاعدة من التحليل الكهربائي أو الطحالب داخل قبة علوية مضغوطة لتغذية خلية وقود تحوّل التفاعل الكيميائي إلى كهرباء نقية وماء.',
      scienceEn: 'Electrolysis and bio-algae release buoyant hydrogen (H₂) micro-bubbles captured inside a pressurized surface dome that feeds a Proton Exchange Membrane (PEM) fuel cell.',
      realWorldAr: 'تمثل خلايا وقود الهيدروجين الأخضر وتجميع الغاز الحيوي المائي ركيزة رئيسية في أنظمة الطاقة النظيفة الحديثة.',
      realWorldEn: 'Green hydrogen electrolysis domes and photobioreactor fuel cells are central pillars of clean marine energy.',
      formula: '2H₂ + O₂ → 2H₂O + 572 kJ',
      baseCost: 10500,
      costGrowth: 1.68,
      baseEnergyPerHit: 420.0,
      passiveOutputPerSec: 185.0,
      zoneX: 0.80,
      zoneY: 0.17,
      zoneRadius: 0.125,
      accentColor: Color(0xFF34D399),
      secondaryColor: Color(0xFF10B981),
      icon: Icons.eco_rounded,
      preferredBubbleKind: BubbleKind.hydrogen,
      minStageIndex: 2,
    ),
    BubbleGeneratorSpec(
      type: BubbleEnergyType.minnaertResonance,
      order: 9,
      code: 'MNR-09',
      nameAr: 'قيثارة الرنين الصوتي (Minnaert)',
      nameEn: 'Minnaert Resonance Harp',
      taglineAr: 'تناغم ترددات الفقاعات لصنع موجات رنين ومضاعف Combo هائل',
      taglineEn:
          'Harmonic bubble oscillation waves building live combo multipliers',
      scienceAr: 'تتذبذب كل فقاعة في الماء بتردد مينارت الطبيعي الذي يتناسب عكسياً مع نصف قطرها؛ وعند مرور الفقاعات بأحجام متناغمة عبر مرنانات مضبوطة يتضاعف الرنين الصوتي والطاقة الناتجة.',
      scienceEn: 'Every underwater bubble rings at its Minnaert natural frequency inversely proportional to radius; synchronized streams excite tuned acoustic resonators and amplify whole-tank output.',
      realWorldAr: 'يُستخدم رنين مينارت في الصوتيات البحرية وتطوير محوّلات الطاقة الصوتية المائية ومضخمات الموجات.',
      realWorldEn: 'Minnaert resonance underpins marine acoustics, bubbly-liquid metamaterials, and harmonic hydro-acoustic harvesters.',
      formula: 'f = (1 / 2πR) · √(3γP₀ / ρ)',
      baseCost: 22000,
      costGrowth: 1.72,
      baseEnergyPerHit: 760.0,
      passiveOutputPerSec: 340.0,
      zoneX: 0.50,
      zoneY: 0.45,
      zoneRadius: 0.12,
      accentColor: Color(0xFFFACC15),
      secondaryColor: Color(0xFFEAB308),
      icon: Icons.graphic_eq_rounded,
      preferredBubbleKind: BubbleKind.resonant,
      minStageIndex: 2,
    ),
  ];

  static final Map<BubbleEnergyType, BubbleGeneratorSpec> byType = {
    for (final spec in all) spec.type: spec,
  };

  static BubbleGeneratorSpec of(BubbleEnergyType type) => byType[type]!;
}
