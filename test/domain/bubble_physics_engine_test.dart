import 'dart:math' as math;

import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/domain/models/game_snapshot.dart';
import 'package:bubble_energy_game/domain/models/lab_stage.dart';
import 'package:bubble_energy_game/domain/models/synergy_bonus.dart';
import 'package:bubble_energy_game/domain/simulation/bubble_physics_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BubbleGeneratorCatalog', () {
    test('defines all 9 distinct bubble energy generation technologies', () {
      expect(BubbleGeneratorCatalog.all.length, equals(9));
      expect(
        BubbleGeneratorCatalog.all.map((s) => s.type).toSet().length,
        equals(9),
      );
      for (final spec in BubbleGeneratorCatalog.all) {
        expect(spec.nameAr.isNotEmpty, isTrue);
        expect(spec.nameEn.isNotEmpty, isTrue);
        expect(spec.formula.isNotEmpty, isTrue);
        expect(spec.upgradeCost(1), greaterThan(spec.baseCost));
      }
    });
  });

  group('BubblePhysicsEngine', () {
    late BubblePhysicsEngine engine;

    setUp(() {
      engine = BubblePhysicsEngine(random: math.Random(42));
    });

    test(
      'starts with buoyancy turbine unlocked and generates rising bubbles',
      () {
        expect(engine.generatorLevels[BubbleEnergyType.buoyancyTurbine], 1);
        expect(engine.unlockedGeneratorCount, 1);

        final initialEnergy = engine.energy;
        for (var i = 0; i < 60; i++) {
          engine.step(1 / 60);
        }

        expect(engine.bubbles.isNotEmpty, isTrue);
        expect(engine.energy, greaterThan(initialEnergy));
      },
    );

    test(
      'tap injection spawns pressurized bubbles and builds overdrive charge',
      () {
        final beforeCount = engine.bubbles.length;
        final beforeCharge = engine.overdriveCharge;

        engine.injectBurstAt(0.21, 0.72);

        expect(engine.bubbles.length, greaterThan(beforeCount));
        expect(engine.overdriveCharge, greaterThan(beforeCharge));
      },
    );

    test('drag applies directional current to nearby bubbles', () {
      engine.injectBurstAt(0.5, 0.5);
      final target = engine.bubbles.first;
      target.x = 0.5;
      target.y = 0.5;
      target.vx = 0.0;

      engine.applyCurrentDrag(0.5, 0.5, 0.08, -0.02);
      expect(target.vx, greaterThan(0.0));
    });

    test('activating complementary generators enables physics synergies', () {
      engine.energy = 10000;
      expect(engine.activeSynergies, isEmpty);

      final unlockedPiezo = engine.upgradeGenerator(
        BubbleEnergyType.piezoelectricFlags,
      );
      expect(unlockedPiezo, isTrue);
      expect(engine.activeSynergies.any((s) => s.id == 'wake_harvest'), isTrue);

      final mult = SynergyCatalog.combinedMultiplierFor(
        BubbleEnergyType.piezoelectricFlags,
        engine.generatorLevels,
      );
      expect(mult, greaterThan(1.0));
    });

    test('ultrasonic pulse triggers 3x overdrive when fully charged', () {
      engine.injectBurstAt(0.3, 0.7);
      engine.overdriveCharge = 1.0;

      final activated = engine.activateUltrasonicPulse();
      expect(activated, isTrue);
      expect(engine.isOverdriveActive, isTrue);
      expect(engine.overdriveMultiplier, equals(3.0));
      expect(engine.overdriveCharge, equals(0.0));
    });

    test('stage progression unlocks advanced generators cleanly', () {
      // MHD Dynamo requires Stage 2 (index 1)
      engine.energy = 50000;
      expect(engine.upgradeGenerator(BubbleEnergyType.mhdDynamo), isFalse);

      final unlockedStage2 = engine.unlockOrSelectStage(1);
      expect(unlockedStage2, isTrue);
      expect(engine.currentStageIndex, equals(1));
      expect(engine.currentStage, equals(LabStageCatalog.at(1)));

      expect(engine.upgradeGenerator(BubbleEnergyType.mhdDynamo), isTrue);
      expect(engine.generatorLevels[BubbleEnergyType.mhdDynamo], equals(1));
    });

    test('GameSnapshot round-trips engine progression faithfully', () {
      engine.energy = 1234.5;
      engine.lifetimeEnergy = 9876.5;
      engine.spargerLevel = 4;
      engine.smartGasLevel = 2;
      engine.isArabic = false;
      engine.generatorLevels[BubbleEnergyType.sonoluminescence] = 3;

      final json = engine.toSnapshot().toJson();
      final restored = BubblePhysicsEngine()
        ..loadSnapshot(GameSnapshot.fromJson(json));

      expect(restored.energy, closeTo(1234.5, 0.001));
      expect(restored.lifetimeEnergy, closeTo(9876.5, 0.001));
      expect(restored.spargerLevel, equals(4));
      expect(restored.smartGasLevel, equals(2));
      expect(restored.isArabic, isFalse);
      expect(restored.generatorLevels[BubbleEnergyType.sonoluminescence], 3);
    });
  });
}
