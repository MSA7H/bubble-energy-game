import 'bubble_energy_type.dart';

/// Immutable, JSON-serializable snapshot of persistent game progression.
class GameSnapshot {
  const GameSnapshot({
    required this.energy,
    required this.lifetimeEnergy,
    required this.totalBubblesGenerated,
    required this.generatorLevels,
    required this.energyByType,
    required this.spargerLevel,
    required this.nozzlePowerLevel,
    required this.smartGasLevel,
    required this.currentStageIndex,
    required this.highestUnlockedStage,
    required this.isArabic,
  });

  factory GameSnapshot.initial() {
    return GameSnapshot(
      energy: 30,
      lifetimeEnergy: 30,
      totalBubblesGenerated: 0,
      generatorLevels: {
        for (final type in BubbleEnergyType.values)
          type: type == BubbleEnergyType.buoyancyTurbine ? 1 : 0,
      },
      energyByType: {for (final type in BubbleEnergyType.values) type: 0.0},
      spargerLevel: 1,
      nozzlePowerLevel: 1,
      smartGasLevel: 0,
      currentStageIndex: 0,
      highestUnlockedStage: 0,
      isArabic: true,
    );
  }

  factory GameSnapshot.fromJson(Map<String, dynamic> json) {
    final rawLevels = json['generatorLevels'] as Map<String, dynamic>? ?? {};
    final rawByType = json['energyByType'] as Map<String, dynamic>? ?? {};

    final levels = <BubbleEnergyType, int>{};
    final byType = <BubbleEnergyType, double>{};
    for (final type in BubbleEnergyType.values) {
      final defaultLevel = type == BubbleEnergyType.buoyancyTurbine ? 1 : 0;
      levels[type] = (rawLevels[type.name] as num?)?.toInt() ?? defaultLevel;
      byType[type] = (rawByType[type.name] as num?)?.toDouble() ?? 0.0;
    }

    return GameSnapshot(
      energy: (json['energy'] as num?)?.toDouble() ?? 30.0,
      lifetimeEnergy: (json['lifetimeEnergy'] as num?)?.toDouble() ?? 30.0,
      totalBubblesGenerated:
          (json['totalBubblesGenerated'] as num?)?.toInt() ?? 0,
      generatorLevels: levels,
      energyByType: byType,
      spargerLevel: (json['spargerLevel'] as num?)?.toInt() ?? 1,
      nozzlePowerLevel: (json['nozzlePowerLevel'] as num?)?.toInt() ?? 1,
      smartGasLevel: (json['smartGasLevel'] as num?)?.toInt() ?? 0,
      currentStageIndex: (json['currentStageIndex'] as num?)?.toInt() ?? 0,
      highestUnlockedStage:
          (json['highestUnlockedStage'] as num?)?.toInt() ?? 0,
      isArabic: (json['isArabic'] as bool?) ?? true,
    );
  }

  final double energy;
  final double lifetimeEnergy;
  final int totalBubblesGenerated;
  final Map<BubbleEnergyType, int> generatorLevels;
  final Map<BubbleEnergyType, double> energyByType;
  final int spargerLevel;
  final int nozzlePowerLevel;
  final int smartGasLevel;
  final int currentStageIndex;
  final int highestUnlockedStage;
  final bool isArabic;

  Map<String, dynamic> toJson() {
    return {
      'energy': energy,
      'lifetimeEnergy': lifetimeEnergy,
      'totalBubblesGenerated': totalBubblesGenerated,
      'generatorLevels': {
        for (final entry in generatorLevels.entries)
          entry.key.name: entry.value,
      },
      'energyByType': {
        for (final entry in energyByType.entries) entry.key.name: entry.value,
      },
      'spargerLevel': spargerLevel,
      'nozzlePowerLevel': nozzlePowerLevel,
      'smartGasLevel': smartGasLevel,
      'currentStageIndex': currentStageIndex,
      'highestUnlockedStage': highestUnlockedStage,
      'isArabic': isArabic,
    };
  }
}
