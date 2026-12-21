import 'package:material_ui/material_ui.dart';

import 'bubble_energy_type.dart';

/// Progressive aquatic chambers that alter fluid physics and multiply yields.
class LabStage {
  const LabStage({
    required this.index,
    required this.nameAr,
    required this.nameEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.unlockCost,
    required this.pressureAtm,
    required this.temperatureC,
    required this.salinityPpt,
    required this.globalMultiplier,
    required this.buoyancyFactor,
    required this.topWaterColor,
    required this.midWaterColor,
    required this.deepWaterColor,
    required this.causticColor,
    required this.boostedTypes,
    required this.boostFactor,
  });

  final int index;
  final String nameAr;
  final String nameEn;
  final String subtitleAr;
  final String subtitleEn;
  final double unlockCost;
  final double pressureAtm;
  final int temperatureC;
  final int salinityPpt;
  final double globalMultiplier;
  final double buoyancyFactor;
  final Color topWaterColor;
  final Color midWaterColor;
  final Color deepWaterColor;
  final Color causticColor;
  final Set<BubbleEnergyType> boostedTypes;
  final double boostFactor;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String subtitle(bool isArabic) => isArabic ? subtitleAr : subtitleEn;

  double multiplierFor(BubbleEnergyType type) {
    final specialized = boostedTypes.contains(type) ? boostFactor : 1.0;
    return globalMultiplier * specialized;
  }
}

class LabStageCatalog {
  LabStageCatalog._();

  static const List<LabStage> all = [
    LabStage(
      index: 0,
      nameAr: 'المختبر الزجاجي',
      nameEn: 'Glass Bench Tank',
      subtitleAr: 'ماء عذب • ضغط 1 ATM • مثالي لتجارب الطفو والاهتزاز',
      subtitleEn: 'Freshwater • 1 ATM • Ideal for buoyancy & piezo basics',
      unlockCost: 0,
      pressureAtm: 1.0,
      temperatureC: 24,
      salinityPpt: 0,
      globalMultiplier: 1.0,
      buoyancyFactor: 1.0,
      topWaterColor: Color(0xFF0A3D5C),
      midWaterColor: Color(0xFF072840),
      deepWaterColor: Color(0xFF041726),
      causticColor: Color(0xFF38BDF8),
      boostedTypes: {
        BubbleEnergyType.buoyancyTurbine,
        BubbleEnergyType.piezoelectricFlags,
      },
      boostFactor: 1.15,
    ),
    LabStage(
      index: 1,
      nameAr: 'حوض الملوحة والمدّ',
      nameEn: 'Saline Tidal Chamber',
      subtitleAr: 'موصلية كهربائية عالية • يعزز MHD والاحتكاك النانوي TENG',
      subtitleEn: 'High conductivity • Boosts MHD Dynamo & Bubble-TENG',
      unlockCost: 1400,
      pressureAtm: 2.2,
      temperatureC: 28,
      salinityPpt: 38,
      globalMultiplier: 1.55,
      buoyancyFactor: 1.08,
      topWaterColor: Color(0xFF0A4A5A),
      midWaterColor: Color(0xFF062E3C),
      deepWaterColor: Color(0xFF031922),
      causticColor: Color(0xFF2DD4BF),
      boostedTypes: {
        BubbleEnergyType.triboelectricTeng,
        BubbleEnergyType.mhdDynamo,
      },
      boostFactor: 1.35,
    ),
    LabStage(
      index: 2,
      nameAr: 'فوهة الأعماق الحرارية',
      nameEn: 'Geothermal Abyssal Vent',
      subtitleAr:
          'ضغط 4.5 ATM وحرارة جوفية • دفعة هائلة للبخار والتجويف والهيدروجين',
      subtitleEn:
          '4.5 ATM geothermal vent • Supercharges Thermal, Cavitation & H₂',
      unlockCost: 8500,
      pressureAtm: 4.5,
      temperatureC: 86,
      salinityPpt: 44,
      globalMultiplier: 2.4,
      buoyancyFactor: 1.18,
      topWaterColor: Color(0xFF133B4E),
      midWaterColor: Color(0xFF0C2332),
      deepWaterColor: Color(0xFF1A1419),
      causticColor: Color(0xFFFB923C),
      boostedTypes: {
        BubbleEnergyType.thermalSeebeck,
        BubbleEnergyType.cavitationShock,
        BubbleEnergyType.hydrogenFuelCell,
      },
      boostFactor: 1.45,
    ),
    LabStage(
      index: 3,
      nameAr: 'حجرة الرنين الفائق',
      nameEn: 'Ultrasonic Resonance Vault',
      subtitleAr: 'صدى صوتي نقي • يضاعف السونولومينسنس وقيثارة مينارت',
      subtitleEn:
          'Pure acoustic chamber • Amplifies Sonoluminescence & Minnaert Harp',
      unlockCost: 38000,
      pressureAtm: 7.0,
      temperatureC: 42,
      salinityPpt: 35,
      globalMultiplier: 3.8,
      buoyancyFactor: 1.24,
      topWaterColor: Color(0xFF0A3264),
      midWaterColor: Color(0xFF071E42),
      deepWaterColor: Color(0xFF030F26),
      causticColor: Color(0xFF60A5FA),
      boostedTypes: {
        BubbleEnergyType.sonoluminescence,
        BubbleEnergyType.minnaertResonance,
      },
      boostFactor: 1.60,
    ),
    LabStage(
      index: 4,
      nameAr: 'المفاعل المحيطي الفائق',
      nameEn: 'Abyssal Super-Fluid Core',
      subtitleAr:
          'ضغط سحيق 12 ATM • مضاعف شامل ×6.5 لجميع مولدات الفقاعات التسعة!',
      subtitleEn:
          '12 ATM deep core • ×6.5 multiplier across all 9 bubble generators!',
      unlockCost: 165000,
      pressureAtm: 12.0,
      temperatureC: 94,
      salinityPpt: 65,
      globalMultiplier: 6.5,
      buoyancyFactor: 1.32,
      topWaterColor: Color(0xFF07404A),
      midWaterColor: Color(0xFF04242E),
      deepWaterColor: Color(0xFF021118),
      causticColor: Color(0xFF34D399),
      boostedTypes: {
        BubbleEnergyType.buoyancyTurbine,
        BubbleEnergyType.piezoelectricFlags,
        BubbleEnergyType.triboelectricTeng,
        BubbleEnergyType.cavitationShock,
        BubbleEnergyType.sonoluminescence,
        BubbleEnergyType.mhdDynamo,
        BubbleEnergyType.thermalSeebeck,
        BubbleEnergyType.hydrogenFuelCell,
        BubbleEnergyType.minnaertResonance,
      },
      boostFactor: 1.20,
    ),
  ];

  static LabStage at(int index) => all[index.clamp(0, all.length - 1)];
}
