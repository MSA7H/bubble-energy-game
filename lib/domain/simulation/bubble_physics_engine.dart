import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../ui/core/energy_formatter.dart';
import '../models/bubble_energy_type.dart';
import '../models/bubble_particle.dart';
import '../models/energy_effect.dart';
import '../models/game_snapshot.dart';
import '../models/lab_stage.dart';
import '../models/synergy_bonus.dart';

/// Pure-Dart fluid & energy physics engine driving all 9 bubble power systems.
class BubblePhysicsEngine {
  BubblePhysicsEngine({math.Random? random}) : _rng = random ?? math.Random();

  final math.Random _rng;

  static const int maxBubbles = 120;
  static const int maxEffects = 90;

  // Persistent progression state
  double energy = 30.0;
  double lifetimeEnergy = 30.0;
  int totalBubblesGenerated = 0;
  int spargerLevel = 1;
  int nozzlePowerLevel = 1;
  int smartGasLevel = 0;
  int currentStageIndex = 0;
  int highestUnlockedStage = 0;
  bool isArabic = true;

  final Map<BubbleEnergyType, int> generatorLevels = {
    for (final type in BubbleEnergyType.values)
      type: type == BubbleEnergyType.buoyancyTurbine ? 1 : 0,
  };

  final Map<BubbleEnergyType, double> energyByType = {
    for (final type in BubbleEnergyType.values) type: 0.0,
  };

  // Live physics entities
  final List<BubbleParticle> bubbles = <BubbleParticle>[];
  final List<EnergyEffect> effects = <EnergyEffect>[];

  // Live animated machine states (read by the tank CustomPainter)
  double simulationTime = 0.0;
  double turbineAngle = 0.0;
  double turbineAngularVelocity = 0.9;
  double piezoFlex = 0.0;
  double piezoVelocity = 0.0;
  double tengPulse = 0.0;
  double cavitationPulse = 0.0;
  double sonoFlashGlow = 0.0;
  double mhdFluxGlow = 0.0;
  double thermalGlow = 0.0;
  double hydrogenDomeCharge = 0.0;
  double resonanceWavePhase = 0.0;

  // Live gameplay amplifiers
  double resonanceCombo = 1.0;
  double _comboDecayTimer = 0.0;
  double overdriveCharge = 0.35; // 0.0 -> 1.0
  double overdriveRemaining = 0.0; // seconds remaining of 3x Ultrasonic Pulse

  // Spawner & power metering accumulators
  int _nextBubbleId = 1;
  double _spargerAccumulator = 0.0;
  double _dragBubbleCooldown = 0.0;

  // Rolling power window (last 1.5s divided into 15 buckets of 0.1s)
  static const int _powerBucketCount = 15;
  static const double _powerBucketDuration = 0.1;
  final List<double> _powerBuckets = List<double>.filled(
    _powerBucketCount,
    0.0,
  );
  int _powerBucketIndex = 0;
  double _powerBucketTimer = 0.0;

  LabStage get currentStage => LabStageCatalog.at(currentStageIndex);

  bool get isOverdriveActive => overdriveRemaining > 0.0;

  double get overdriveMultiplier => isOverdriveActive ? 3.0 : 1.0;

  /// Smooth live total power output in Watts (Joules / second).
  double get currentPowerWatts {
    var sum = 0.0;
    for (final bucket in _powerBuckets) {
      sum += bucket;
    }
    return sum / (_powerBucketCount * _powerBucketDuration);
  }

  /// Number of unlocked generators out of 9.
  int get unlockedGeneratorCount =>
      generatorLevels.values.where((lvl) => lvl > 0).length;

  /// Active cross-generator physics synergies.
  List<SynergyBonus> get activeSynergies =>
      SynergyCatalog.activeSynergies(generatorLevels);

  /// Cost calculations for nozzle/sparger upgrades.
  double get spargerUpgradeCost => 45.0 * math.pow(1.65, spargerLevel - 1);
  double get nozzleUpgradeCost => 55.0 * math.pow(1.70, nozzlePowerLevel - 1);
  double get smartGasUpgradeCost => 180.0 * math.pow(1.95, smartGasLevel);

  double get autoBubblesPerSecond => 2.2 + (spargerLevel - 1) * 1.35;

  /// Loads state from a persisted snapshot.
  void loadSnapshot(GameSnapshot snapshot) {
    energy = snapshot.energy;
    lifetimeEnergy = snapshot.lifetimeEnergy;
    totalBubblesGenerated = snapshot.totalBubblesGenerated;
    spargerLevel = snapshot.spargerLevel.clamp(1, 50);
    nozzlePowerLevel = snapshot.nozzlePowerLevel.clamp(1, 50);
    smartGasLevel = snapshot.smartGasLevel.clamp(0, 20);
    currentStageIndex = snapshot.currentStageIndex.clamp(
      0,
      LabStageCatalog.all.length - 1,
    );
    highestUnlockedStage = snapshot.highestUnlockedStage.clamp(
      currentStageIndex,
      LabStageCatalog.all.length - 1,
    );
    isArabic = snapshot.isArabic;

    for (final type in BubbleEnergyType.values) {
      generatorLevels[type] =
          snapshot.generatorLevels[type] ??
          (type == BubbleEnergyType.buoyancyTurbine ? 1 : 0);
      energyByType[type] = snapshot.energyByType[type] ?? 0.0;
    }
  }

  /// Captures current progression into an immutable snapshot.
  GameSnapshot toSnapshot() {
    return GameSnapshot(
      energy: energy,
      lifetimeEnergy: lifetimeEnergy,
      totalBubblesGenerated: totalBubblesGenerated,
      generatorLevels: Map<BubbleEnergyType, int>.from(generatorLevels),
      energyByType: Map<BubbleEnergyType, double>.from(energyByType),
      spargerLevel: spargerLevel,
      nozzlePowerLevel: nozzlePowerLevel,
      smartGasLevel: smartGasLevel,
      currentStageIndex: currentStageIndex,
      highestUnlockedStage: highestUnlockedStage,
      isArabic: isArabic,
    );
  }

  void resetProgress() {
    final keepArabic = isArabic;
    loadSnapshot(GameSnapshot.initial());
    isArabic = keepArabic;
    bubbles.clear();
    effects.clear();
    resonanceCombo = 1.0;
    overdriveCharge = 0.35;
    overdriveRemaining = 0.0;
    hydrogenDomeCharge = 0.0;
    for (var i = 0; i < _powerBuckets.length; i++) {
      _powerBuckets[i] = 0.0;
    }
  }

  /// Advances the entire physics and energy economy by [dt] seconds.
  void step(double dt) {
    final clampedDt = dt.clamp(0.001, 0.05);
    simulationTime += clampedDt;
    _dragBubbleCooldown = math.max(0.0, _dragBubbleCooldown - clampedDt);

    // Advance power rolling window
    _powerBucketTimer += clampedDt;
    while (_powerBucketTimer >= _powerBucketDuration) {
      _powerBucketTimer -= _powerBucketDuration;
      _powerBucketIndex = (_powerBucketIndex + 1) % _powerBucketCount;
      _powerBuckets[_powerBucketIndex] = 0.0;
    }

    // Overdrive timer & natural charge
    if (overdriveRemaining > 0.0) {
      overdriveRemaining = math.max(0.0, overdriveRemaining - clampedDt);
    } else {
      overdriveCharge = (overdriveCharge + clampedDt * 0.055).clamp(0.0, 1.0);
    }

    // Resonance combo smooth decay
    if (resonanceCombo > 1.0) {
      _comboDecayTimer += clampedDt;
      if (_comboDecayTimer > 2.2) {
        resonanceCombo = math.max(1.0, resonanceCombo - clampedDt * 0.42);
      }
    }

    // Machine animations & damping
    turbineAngle += turbineAngularVelocity * clampedDt;
    turbineAngularVelocity = math.max(
      0.55,
      turbineAngularVelocity - clampedDt * 1.4,
    );

    // Harmonic spring physics for piezoelectric flags
    const springK = 38.0;
    const dampingC = 3.2;
    final piezoAccel = -springK * piezoFlex - dampingC * piezoVelocity;
    piezoVelocity += piezoAccel * clampedDt;
    piezoFlex = (piezoFlex + piezoVelocity * clampedDt).clamp(-1.0, 1.0);

    tengPulse = math.max(0.0, tengPulse - clampedDt * 2.4);
    cavitationPulse = math.max(0.0, cavitationPulse - clampedDt * 2.2);
    sonoFlashGlow = math.max(0.0, sonoFlashGlow - clampedDt * 2.8);
    mhdFluxGlow = math.max(0.0, mhdFluxGlow - clampedDt * 2.0);
    thermalGlow = math.max(0.0, thermalGlow - clampedDt * 1.8);
    resonanceWavePhase += clampedDt * (2.6 + resonanceCombo * 0.9);

    // Baseline passive generation (steady background flow)
    _applyPassiveGeneration(clampedDt);

    // Automatic bottom sparger bubble injection
    final effectiveRate =
        autoBubblesPerSecond * (isOverdriveActive ? 1.85 : 1.0);
    _spargerAccumulator += effectiveRate * clampedDt;
    while (_spargerAccumulator >= 1.0) {
      _spargerAccumulator -= 1.0;
      _spawnSpargerBubble();
    }

    // Thermal updraft synergy boosts upward buoyancy velocity
    final hasThermalUpdraft =
        (generatorLevels[BubbleEnergyType.thermalSeebeck] ?? 0) > 0 &&
        (generatorLevels[BubbleEnergyType.buoyancyTurbine] ?? 0) > 0;
    final thermalLiftBonus = hasThermalUpdraft ? 1.25 : 1.0;
    final stage = currentStage;

    // Integrate bubble physics & resolve generator interactions
    for (final bubble in bubbles) {
      if (!bubble.alive) continue;
      bubble.age += clampedDt;
      bubble.wobblePhase += bubble.wobbleFreq * clampedDt;

      // Archimedes upward buoyancy scales with bubble radius & gas species
      final speciesBuoyancy = switch (bubble.kind) {
        BubbleKind.hydrogen => 1.32,
        BubbleKind.vapor => 1.24,
        BubbleKind.resonant => 1.08,
        BubbleKind.ferro => 0.96,
        BubbleKind.air => 1.0,
      };
      final buoyancyAccel =
          (0.34 + bubble.radius * 12.0) *
          stage.buoyancyFactor *
          thermalLiftBonus *
          speciesBuoyancy *
          (isOverdriveActive ? 1.25 : 1.0);

      // Upward force (negative y is up) + hydrodynamic drag
      bubble.vy -= buoyancyAccel * clampedDt;
      final terminalVy =
          -(0.24 + bubble.radius * 8.5) *
          stage.buoyancyFactor *
          speciesBuoyancy;
      if (bubble.vy < terminalVy) {
        bubble.vy += (terminalVy - bubble.vy) * math.min(1.0, clampedDt * 5.0);
      }

      // Lateral vortex wobble & viscous damping
      final wobbleAccel = math.sin(bubble.wobblePhase) * 0.11;
      bubble.vx += wobbleAccel * clampedDt;
      bubble.vx *= math.pow(0.18, clampedDt).toDouble();

      bubble.x += bubble.vx * clampedDt;
      bubble.y += bubble.vy * clampedDt;

      // Boyle's law gentle expansion as hydrostatic pressure lowers near surface
      bubble.radius = (bubble.radius + clampedDt * 0.00055).clamp(0.007, 0.032);
      bubble.charge = math.max(0.0, bubble.charge - clampedDt * 0.8);

      // Soft wall bounce
      if (bubble.x < 0.04) {
        bubble.x = 0.04;
        bubble.vx = bubble.vx.abs() * 0.55;
      } else if (bubble.x > 0.96) {
        bubble.x = 0.96;
        bubble.vx = -bubble.vx.abs() * 0.55;
      }

      // Check interactions with all unlocked generators
      _resolveGeneratorCollisions(bubble);

      // Surface pop at water line (y <= 0.075)
      if (bubble.y <= 0.075) {
        bubble.alive = false;
        _spawnEffect(
          EnergyEffect(
            kind: EffectKind.waterRipple,
            x: bubble.x,
            y: 0.078,
            color: stage.causticColor,
            maxLifetime: 0.45,
            maxRadius: 0.032 + bubble.radius,
          ),
        );
      }
    }

    bubbles.removeWhere((b) => !b.alive);

    // Update ephemeral visual effects
    for (final effect in effects) {
      effect.elapsed += clampedDt;
      if (effect.kind == EffectKind.floatingText) {
        effect.y -= clampedDt * 0.085;
      }
    }
    effects.removeWhere((e) => e.isExpired);
  }

  /// Player tap inside the tank: injects pressurized bubble burst + ripple.
  void injectBurstAt(double normX, double normY) {
    final x = normX.clamp(0.07, 0.93);
    final y = normY.clamp(0.16, 0.94);

    final count = (3 + nozzlePowerLevel ~/ 2).clamp(3, 9);
    for (var i = 0; i < count; i++) {
      final spreadX = (_rng.nextDouble() - 0.5) * 0.07;
      final spreadY = (_rng.nextDouble() - 0.5) * 0.045;
      final kind = _pickBubbleKind(preferSmart: true);
      final baseRadius =
          (0.012 + _rng.nextDouble() * 0.009 + nozzlePowerLevel * 0.0005).clamp(
            0.011,
            0.026,
          );
      _addBubble(
        BubbleParticle(
          id: _nextBubbleId++,
          x: (x + spreadX).clamp(0.05, 0.95),
          y: (y + spreadY).clamp(0.12, 0.95),
          vx: (_rng.nextDouble() - 0.5) * 0.14,
          vy: -0.10 - _rng.nextDouble() * 0.14,
          radius: baseRadius,
          kind: kind,
          wobblePhase: _rng.nextDouble() * math.pi * 2,
          wobbleFreq: 3.5 + _rng.nextDouble() * 3.0,
          temperature: kind == BubbleKind.vapor ? 1.8 : 1.0,
          fromPlayer: true,
        ),
      );
    }

    overdriveCharge = (overdriveCharge + 0.035).clamp(0.0, 1.0);

    _spawnEffect(
      EnergyEffect(
        kind: EffectKind.waterRipple,
        x: x,
        y: y,
        color: currentStage.causticColor,
        maxLifetime: 0.42,
        maxRadius: 0.065,
      ),
    );
  }

  /// Player drag inside the tank: creates directed fluid current steering bubbles
  /// toward high-value generators and emits a stream of bubbles.
  void applyCurrentDrag(
    double normX,
    double normY,
    double deltaNormX,
    double deltaNormY,
  ) {
    final x = normX.clamp(0.06, 0.94);
    final y = normY.clamp(0.12, 0.95);

    // Push nearby bubbles along the player's drag vector
    for (final bubble in bubbles) {
      final dx = bubble.x - x;
      final dy = bubble.y - y;
      final distSq = dx * dx + dy * dy;
      if (distSq < 0.038) {
        final falloff = 1.0 - math.sqrt(distSq) / 0.195;
        bubble.vx += deltaNormX * 4.5 * falloff;
        bubble.vy += deltaNormY * 3.5 * falloff;
      }
    }

    // Emit continuous trail bubbles during drag
    if (_dragBubbleCooldown <= 0.0) {
      _dragBubbleCooldown = 0.055;
      final kind = _pickBubbleKind(preferSmart: true);
      _addBubble(
        BubbleParticle(
          id: _nextBubbleId++,
          x: x,
          y: y,
          vx: deltaNormX * 2.2 + (_rng.nextDouble() - 0.5) * 0.05,
          vy: math.min(-0.08, deltaNormY * 2.0 - 0.08),
          radius: (0.011 + _rng.nextDouble() * 0.008).clamp(0.010, 0.023),
          kind: kind,
          wobblePhase: _rng.nextDouble() * math.pi * 2,
          wobbleFreq: 4.0 + _rng.nextDouble() * 2.5,
          temperature: kind == BubbleKind.vapor ? 1.8 : 1.0,
          fromPlayer: true,
        ),
      );
      overdriveCharge = (overdriveCharge + 0.008).clamp(0.0, 1.0);
    }
  }

  /// Triggers the active Ultrasonic Overdrive Pulse skill (3x energy + cascade).
  bool activateUltrasonicPulse() {
    if (overdriveCharge < 1.0 || isOverdriveActive) return false;
    overdriveCharge = 0.0;
    overdriveRemaining = 6.0;
    cavitationPulse = 1.0;
    sonoFlashGlow = 1.0;
    resonanceCombo = (resonanceCombo + 0.75).clamp(1.0, 4.0);
    _comboDecayTimer = 0.0;

    _spawnEffect(
      EnergyEffect(
        kind: EffectKind.shockwave,
        x: 0.5,
        y: 0.5,
        color: const Color(0xFF38BDF8),
        maxLifetime: 0.85,
        maxRadius: 0.65,
      ),
    );

    // Trigger immediate cavitation/resonance energy burst from existing bubbles
    var pulseTotal = 0.0;
    final unlocked = BubbleGeneratorCatalog.all
        .where((spec) => (generatorLevels[spec.type] ?? 0) > 0)
        .toList();

    for (final bubble in bubbles.take(18)) {
      if (unlocked.isEmpty) break;
      final spec = unlocked[_rng.nextInt(unlocked.length)];
      final level = generatorLevels[spec.type] ?? 1;
      final gain =
          spec.energyPerHit(level) *
          0.95 *
          currentStage.multiplierFor(spec.type) *
          SynergyCatalog.combinedMultiplierFor(spec.type, generatorLevels) *
          resonanceCombo *
          overdriveMultiplier;
      _creditEnergy(gain, spec.type);
      pulseTotal += gain;
      _spawnEffect(
        EnergyEffect(
          kind: EffectKind.sonoluminescenceFlash,
          x: bubble.x,
          y: bubble.y,
          color: const Color(0xFF93C5FD),
          maxLifetime: 0.45,
          maxRadius: 0.055,
        ),
      );
    }

    if (pulseTotal > 0) {
      _spawnEffect(
        EnergyEffect(
          kind: EffectKind.floatingText,
          x: 0.5,
          y: 0.36,
          color: const Color(0xFFFACC15),
          maxLifetime: 1.25,
          label: '⚡ +${EnergyFormatter.formatJoules(pulseTotal)}',
        ),
      );
    }

    return true;
  }

  /// Purchases or upgrades one of the 9 bubble-energy generators.
  bool upgradeGenerator(BubbleEnergyType type) {
    final spec = BubbleGeneratorCatalog.of(type);
    if (highestUnlockedStage < spec.minStageIndex) return false;
    final level = generatorLevels[type] ?? 0;
    final cost = spec.upgradeCost(level);
    if (energy < cost) return false;

    energy -= cost;
    generatorLevels[type] = level + 1;

    // Celebration ripple at the generator's location in the tank
    _spawnEffect(
      EnergyEffect(
        kind: EffectKind.harmonicRing,
        x: spec.zoneX,
        y: spec.zoneY,
        color: spec.accentColor,
        maxLifetime: 0.65,
        maxRadius: 0.14,
      ),
    );
    return true;
  }

  bool upgradeSparger() {
    final cost = spargerUpgradeCost;
    if (energy < cost) return false;
    energy -= cost;
    spargerLevel += 1;
    return true;
  }

  bool upgradeNozzlePower() {
    final cost = nozzleUpgradeCost;
    if (energy < cost) return false;
    energy -= cost;
    nozzlePowerLevel += 1;
    return true;
  }

  bool upgradeSmartGas() {
    final cost = smartGasUpgradeCost;
    if (energy < cost) return false;
    energy -= cost;
    smartGasLevel += 1;
    return true;
  }

  bool unlockOrSelectStage(int index) {
    if (index < 0 || index >= LabStageCatalog.all.length) return false;
    if (index <= highestUnlockedStage) {
      currentStageIndex = index;
      return true;
    }
    if (index != highestUnlockedStage + 1) return false;
    final stage = LabStageCatalog.at(index);
    if (energy < stage.unlockCost) return false;

    energy -= stage.unlockCost;
    highestUnlockedStage = index;
    currentStageIndex = index;
    _spawnEffect(
      EnergyEffect(
        kind: EffectKind.shockwave,
        x: 0.5,
        y: 0.5,
        color: stage.causticColor,
        maxLifetime: 0.9,
        maxRadius: 0.7,
      ),
    );
    return true;
  }

  void _applyPassiveGeneration(double dt) {
    final stage = currentStage;
    for (final spec in BubbleGeneratorCatalog.all) {
      final level = generatorLevels[spec.type] ?? 0;
      if (level <= 0) continue;
      final watts =
          spec.passiveWatts(level) *
          stage.multiplierFor(spec.type) *
          SynergyCatalog.combinedMultiplierFor(spec.type, generatorLevels) *
          resonanceCombo *
          overdriveMultiplier;
      _creditEnergy(watts * dt, spec.type);
    }
  }

  void _spawnSpargerBubble() {
    // Choose a bottom diffuser lane biased gently toward unlocked generators
    final unlocked = BubbleGeneratorCatalog.all
        .where((s) => (generatorLevels[s.type] ?? 0) > 0)
        .toList();

    double spawnX;
    if (unlocked.isNotEmpty && _rng.nextDouble() < 0.72) {
      final target = unlocked[_rng.nextInt(unlocked.length)];
      spawnX = (target.zoneX + (_rng.nextDouble() - 0.5) * 0.14).clamp(
        0.08,
        0.92,
      );
    } else {
      spawnX = 0.10 + _rng.nextDouble() * 0.80;
    }

    final kind = _pickBubbleKind(preferSmart: false);
    final radius = (0.0095 + _rng.nextDouble() * 0.0115).clamp(0.009, 0.023);

    _addBubble(
      BubbleParticle(
        id: _nextBubbleId++,
        x: spawnX,
        y: 0.945,
        vx: (_rng.nextDouble() - 0.5) * 0.04,
        vy: -0.09 - _rng.nextDouble() * 0.06,
        radius: radius,
        kind: kind,
        wobblePhase: _rng.nextDouble() * math.pi * 2,
        wobbleFreq: 3.0 + _rng.nextDouble() * 3.0,
        temperature: kind == BubbleKind.vapor ? 1.85 : 1.0,
      ),
    );
  }

  BubbleKind _pickBubbleKind({required bool preferSmart}) {
    final smartChance = ((smartGasLevel * 0.14) + (preferSmart ? 0.12 : 0.0))
        .clamp(0.0, 0.78);
    if (_rng.nextDouble() > smartChance) {
      // Allow natural hot vapor / H2 if those generators are already built
      if ((generatorLevels[BubbleEnergyType.thermalSeebeck] ?? 0) > 0 &&
          _rng.nextDouble() < 0.18) {
        return BubbleKind.vapor;
      }
      if ((generatorLevels[BubbleEnergyType.hydrogenFuelCell] ?? 0) > 0 &&
          _rng.nextDouble() < 0.18) {
        return BubbleKind.hydrogen;
      }
      return BubbleKind.air;
    }

    final candidates = <BubbleKind>[
      if ((generatorLevels[BubbleEnergyType.thermalSeebeck] ?? 0) > 0 ||
          smartGasLevel >= 1)
        BubbleKind.vapor,
      if ((generatorLevels[BubbleEnergyType.mhdDynamo] ?? 0) > 0 ||
          smartGasLevel >= 2)
        BubbleKind.ferro,
      if ((generatorLevels[BubbleEnergyType.hydrogenFuelCell] ?? 0) > 0 ||
          smartGasLevel >= 2)
        BubbleKind.hydrogen,
      if ((generatorLevels[BubbleEnergyType.sonoluminescence] ?? 0) > 0 ||
          (generatorLevels[BubbleEnergyType.minnaertResonance] ?? 0) > 0 ||
          smartGasLevel >= 3)
        BubbleKind.resonant,
    ];

    if (candidates.isEmpty) return BubbleKind.air;
    return candidates[_rng.nextInt(candidates.length)];
  }

  void _resolveGeneratorCollisions(BubbleParticle bubble) {
    final stage = currentStage;

    for (final spec in BubbleGeneratorCatalog.all) {
      final level = generatorLevels[spec.type] ?? 0;
      if (level <= 0) continue;
      if (bubble.hitGenerators.contains(spec.type)) continue;

      final dx = bubble.x - spec.zoneX;
      final dy = bubble.y - spec.zoneY;
      final hitRadius = spec.zoneRadius + bubble.radius * 0.6;
      if (dx * dx + dy * dy > hitRadius * hitRadius) continue;

      bubble.hitGenerators.add(spec.type);

      // Species affinity & player injection bonuses
      final speciesBonus =
          bubble.kind == spec.preferredBubbleKind &&
              bubble.kind != BubbleKind.air
          ? 1.75
          : 1.0;
      final playerBonus = bubble.fromPlayer
          ? (1.18 + (nozzlePowerLevel - 1) * 0.08)
          : 1.0;
      final volumeBonus = (0.75 + bubble.relativeVolume * 0.25).clamp(
        0.75,
        2.2,
      );

      var gain =
          spec.energyPerHit(level) *
          speciesBonus *
          playerBonus *
          volumeBonus *
          stage.multiplierFor(spec.type) *
          SynergyCatalog.combinedMultiplierFor(spec.type, generatorLevels) *
          resonanceCombo *
          overdriveMultiplier;

      // Apply technology-specific physics behavior & visuals
      switch (spec.type) {
        case BubbleEnergyType.buoyancyTurbine:
          turbineAngularVelocity =
              (turbineAngularVelocity + 1.15 * bubble.relativeVolume).clamp(
                0.6,
                14.0,
              );
          bubble.vx += 0.05;

        case BubbleEnergyType.piezoelectricFlags:
          piezoVelocity += (bubble.x >= spec.zoneX ? 1.0 : -1.0) * 6.5;
          bubble.charge = 0.7;

        case BubbleEnergyType.triboelectricTeng:
          // Aligns bubble smoothly inside the dielectric vertical tube
          bubble.x += (spec.zoneX - bubble.x) * 0.35;
          bubble.charge = 1.0;
          tengPulse = 1.0;
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.electricArc,
              x: spec.zoneX,
              y: bubble.y,
              color: spec.accentColor,
              maxLifetime: 0.32,
              maxRadius: 0.06,
              angle: (_rng.nextDouble() - 0.5) * 0.8,
            ),
          );

        case BubbleEnergyType.cavitationShock:
          cavitationPulse = 1.0;
          bubble.alive = false; // Implodes into micro-jets!
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.shockwave,
              x: bubble.x,
              y: bubble.y,
              color: spec.accentColor,
              maxLifetime: 0.48,
              maxRadius: 0.11,
            ),
          );
          // Spawn 2 tiny high-velocity micro-daughter bubbles
          for (var i = 0; i < 2; i++) {
            _addBubble(
              BubbleParticle(
                id: _nextBubbleId++,
                x: (bubble.x + (i == 0 ? -0.02 : 0.02)).clamp(0.05, 0.95),
                y: bubble.y - 0.02,
                vx: (i == 0 ? -0.11 : 0.11),
                vy: -0.22,
                radius: 0.0085,
                kind: BubbleKind.resonant,
                wobblePhase: _rng.nextDouble() * math.pi * 2,
                wobbleFreq: 6.0,
              ),
            );
          }

        case BubbleEnergyType.sonoluminescence:
          sonoFlashGlow = 1.0;
          bubble.alive = false; // Adiabatic collapse emits star-flash!
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.sonoluminescenceFlash,
              x: bubble.x,
              y: bubble.y,
              color: const Color(0xFFBAE6FD),
              maxLifetime: 0.42,
              maxRadius: 0.095,
            ),
          );

        case BubbleEnergyType.mhdDynamo:
          mhdFluxGlow = 1.0;
          bubble.charge = 0.9;
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.harmonicRing,
              x: spec.zoneX,
              y: spec.zoneY,
              color: spec.accentColor,
              maxLifetime: 0.4,
              maxRadius: 0.09,
            ),
          );

        case BubbleEnergyType.thermalSeebeck:
          thermalGlow = 1.0;
          if (bubble.kind == BubbleKind.vapor) {
            bubble.alive = false; // Vapor condenses on cool Seebeck fins!
          }
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.steamMist,
              x: bubble.x,
              y: spec.zoneY + 0.02,
              color: spec.secondaryColor,
              maxLifetime: 0.55,
              maxRadius: 0.08,
            ),
          );

        case BubbleEnergyType.hydrogenFuelCell:
          bubble.alive = false; // Captured in surface dome!
          final fillDelta = bubble.kind == BubbleKind.hydrogen ? 0.28 : 0.14;
          hydrogenDomeCharge += fillDelta;
          if (hydrogenDomeCharge >= 1.0) {
            hydrogenDomeCharge = 0.0;
            gain *= 2.4; // PEM Fuel Cell Ignition Burst!
            _spawnEffect(
              EnergyEffect(
                kind: EffectKind.fuelBurst,
                x: spec.zoneX,
                y: spec.zoneY,
                color: spec.accentColor,
                maxLifetime: 0.62,
                maxRadius: 0.14,
              ),
            );
          }

        case BubbleEnergyType.minnaertResonance:
          resonanceCombo = (resonanceCombo + 0.16).clamp(1.0, 4.0);
          _comboDecayTimer = 0.0;
          _spawnEffect(
            EnergyEffect(
              kind: EffectKind.harmonicRing,
              x: spec.zoneX,
              y: spec.zoneY,
              color: spec.accentColor,
              maxLifetime: 0.55,
              maxRadius: 0.13,
            ),
          );
      }

      _creditEnergy(gain, spec.type);
      overdriveCharge = (overdriveCharge + 0.012).clamp(0.0, 1.0);

      // Show floating energy popup (throttled gently so canvas stays crisp)
      if (effects.length < maxEffects - 8 && _rng.nextDouble() < 0.72) {
        _spawnEffect(
          EnergyEffect(
            kind: EffectKind.floatingText,
            x: spec.zoneX + (_rng.nextDouble() - 0.5) * 0.06,
            y: spec.zoneY - 0.03,
            color: spec.accentColor,
            maxLifetime: 0.85,
            label: '+${EnergyFormatter.formatJoules(gain)}',
          ),
        );
      }
    }
  }

  void _creditEnergy(double amount, BubbleEnergyType source) {
    if (amount <= 0) return;
    energy += amount;
    lifetimeEnergy += amount;
    energyByType[source] = (energyByType[source] ?? 0.0) + amount;
    _powerBuckets[_powerBucketIndex] += amount;
  }

  void _addBubble(BubbleParticle bubble) {
    if (bubbles.length >= maxBubbles) {
      bubbles.removeAt(0);
    }
    bubbles.add(bubble);
    totalBubblesGenerated += 1;
  }

  void _spawnEffect(EnergyEffect effect) {
    if (effects.length >= maxEffects) {
      effects.removeAt(0);
    }
    effects.add(effect);
  }
}
