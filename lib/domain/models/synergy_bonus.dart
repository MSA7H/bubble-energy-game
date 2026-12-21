import 'package:material_ui/material_ui.dart';

import 'bubble_energy_type.dart';

/// Physics synergy unlocked automatically when complementary bubble systems operate together.
class SynergyBonus {
  const SynergyBonus({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.requiredTypes,
    required this.affectedTypes,
    required this.multiplier,
    required this.color,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final Set<BubbleEnergyType> requiredTypes;
  final Set<BubbleEnergyType> affectedTypes;
  final double multiplier;
  final Color color;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
  String description(bool isArabic) => isArabic ? descriptionAr : descriptionEn;

  bool isActive(Map<BubbleEnergyType, int> levels) {
    return requiredTypes.every((type) => (levels[type] ?? 0) > 0);
  }
}

class SynergyCatalog {
  SynergyCatalog._();

  static const List<SynergyBonus> all = [
    SynergyBonus(
      id: 'wake_harvest',
      nameAr: 'دوامات الطفو المزدوجة',
      nameEn: 'Vortex Wake Harvest',
      descriptionAr:
          'دوامات توربين الطفو تضاعف اهتزاز الأغشية الكهرضغطية (+30%).',
      descriptionEn:
          'Turbine wakes amplify Piezoelectric Flag oscillation (+30%).',
      requiredTypes: {
        BubbleEnergyType.buoyancyTurbine,
        BubbleEnergyType.piezoelectricFlags,
      },
      affectedTypes: {
        BubbleEnergyType.buoyancyTurbine,
        BubbleEnergyType.piezoelectricFlags,
      },
      multiplier: 1.30,
      color: Color(0xFF2DD4BF),
    ),
    SynergyBonus(
      id: 'photonic_implosion',
      nameAr: 'الانهيار الضوئي الفائق',
      nameEn: 'Photonic Implosion',
      descriptionAr: 'التجويف الصوتي يضاعف شدة ومضات السونولومينسنس (+45%).',
      descriptionEn:
          'Cavitation shockwaves supercharge Sonoluminescence flashes (+45%).',
      requiredTypes: {
        BubbleEnergyType.cavitationShock,
        BubbleEnergyType.sonoluminescence,
      },
      affectedTypes: {
        BubbleEnergyType.cavitationShock,
        BubbleEnergyType.sonoluminescence,
      },
      multiplier: 1.45,
      color: Color(0xFF60A5FA),
    ),
    SynergyBonus(
      id: 'thermal_updraft',
      nameAr: 'تيار الحمل الحراري',
      nameEn: 'Thermal Updraft',
      descriptionAr: 'فقاعات البخار الساخنة تسرّع صعود الفقاعات وتعزز التوربين والدينامو (+35%).',
      descriptionEn: 'Hot vapor plumes accelerate rising bubbles, boosting Turbine & MHD (+35%).',
      requiredTypes: {
        BubbleEnergyType.thermalSeebeck,
        BubbleEnergyType.buoyancyTurbine,
      },
      affectedTypes: {
        BubbleEnergyType.thermalSeebeck,
        BubbleEnergyType.buoyancyTurbine,
        BubbleEnergyType.mhdDynamo,
      },
      multiplier: 1.35,
      color: Color(0xFFFB7185),
    ),
    SynergyBonus(
      id: 'self_electrolysis',
      nameAr: 'التحليل الكهربائي الذاتي',
      nameEn: 'Self-Powered Electrolysis',
      descriptionAr: 'نبضات TENG عالية الجهد تفكك ماءً إضافياً لتغذية قبة الهيدروجين (+50%).',
      descriptionEn: 'High-voltage TENG spikes split extra water to feed the H₂ Fuel Cell (+50%).',
      requiredTypes: {
        BubbleEnergyType.triboelectricTeng,
        BubbleEnergyType.hydrogenFuelCell,
      },
      affectedTypes: {
        BubbleEnergyType.triboelectricTeng,
        BubbleEnergyType.hydrogenFuelCell,
      },
      multiplier: 1.50,
      color: Color(0xFF34D399),
    ),
    SynergyBonus(
      id: 'hydro_symphony',
      nameAr: 'السيمفونية الهيدروصوتية',
      nameEn: 'Hydro-Acoustic Symphony',
      descriptionAr: 'تناغم الرنين والاهتزاز والضوء الصوتي يضاعف جميع المولدات الصوتية (+60%).',
      descriptionEn: 'Resonance, Piezo & Sonoluminescence harmonize all acoustic harvesters (+60%).',
      requiredTypes: {
        BubbleEnergyType.minnaertResonance,
        BubbleEnergyType.piezoelectricFlags,
        BubbleEnergyType.sonoluminescence,
      },
      affectedTypes: {
        BubbleEnergyType.piezoelectricFlags,
        BubbleEnergyType.cavitationShock,
        BubbleEnergyType.sonoluminescence,
        BubbleEnergyType.minnaertResonance,
      },
      multiplier: 1.60,
      color: Color(0xFFFACC15),
    ),
  ];

  static double combinedMultiplierFor(
    BubbleEnergyType type,
    Map<BubbleEnergyType, int> levels,
  ) {
    var total = 1.0;
    for (final synergy in all) {
      if (synergy.isActive(levels) && synergy.affectedTypes.contains(type)) {
        total *= synergy.multiplier;
      }
    }
    return total;
  }

  static List<SynergyBonus> activeSynergies(Map<BubbleEnergyType, int> levels) {
    return all.where((s) => s.isActive(levels)).toList(growable: false);
  }
}
