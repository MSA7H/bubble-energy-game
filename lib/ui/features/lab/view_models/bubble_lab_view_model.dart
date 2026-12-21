import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:bubble_energy_game/data/repositories/game_progress_repository.dart';
import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/domain/models/lab_stage.dart';
import 'package:bubble_energy_game/domain/models/synergy_bonus.dart';
import 'package:bubble_energy_game/domain/simulation/bubble_physics_engine.dart';
import 'package:bubble_energy_game/ui/core/app_strings.dart';

/// Presentation ViewModel managing the 60fps simulation loop, commands, and persistence.
class BubbleLabViewModel extends ChangeNotifier {
  BubbleLabViewModel({
    GameProgressRepository? repository,
    BubblePhysicsEngine? engine,
  }) : _repository = repository ?? GameProgressRepository(),
       engine = engine ?? BubblePhysicsEngine();

  final GameProgressRepository _repository;
  final BubblePhysicsEngine engine;

  bool _initialized = false;
  bool get isInitialized => _initialized;

  double _autosaveAccumulator = 0.0;
  String? _statusBanner;
  String? get statusBanner => _statusBanner;
  Timer? _bannerTimer;

  BubbleEnergyType? _highlightedGenerator;
  BubbleEnergyType? get highlightedGenerator => _highlightedGenerator;

  AppStrings get strings => AppStrings(isArabic: engine.isArabic);
  bool get isArabic => engine.isArabic;

  double get energy => engine.energy;
  double get lifetimeEnergy => engine.lifetimeEnergy;
  double get currentPowerWatts => engine.currentPowerWatts;
  int get totalBubblesGenerated => engine.totalBubblesGenerated;
  double get resonanceCombo => engine.resonanceCombo;
  double get overdriveCharge => engine.overdriveCharge;
  double get overdriveRemaining => engine.overdriveRemaining;
  bool get isOverdriveActive => engine.isOverdriveActive;
  LabStage get currentStage => engine.currentStage;
  int get currentStageIndex => engine.currentStageIndex;
  int get highestUnlockedStage => engine.highestUnlockedStage;
  int get unlockedGeneratorCount => engine.unlockedGeneratorCount;
  List<SynergyBonus> get activeSynergies => engine.activeSynergies;

  int generatorLevel(BubbleEnergyType type) =>
      engine.generatorLevels[type] ?? 0;

  double generatorProduced(BubbleEnergyType type) =>
      engine.energyByType[type] ?? 0.0;

  Future<void> initialize() async {
    if (_initialized) return;
    final snapshot = await _repository.load();
    engine.loadSnapshot(snapshot);
    _initialized = true;
    // Seed a lively initial cluster of bubbles so the tank feels alive immediately.
    engine.injectBurstAt(0.24, 0.85);
    engine.injectBurstAt(0.55, 0.88);
    notifyListeners();
  }

  /// Advances physics by [dt] seconds (driven by a Flutter Ticker).
  void tick(double dt) {
    engine.step(dt);
    _autosaveAccumulator += dt;
    if (_autosaveAccumulator >= 4.0) {
      _autosaveAccumulator = 0.0;
      unawaited(persistNow());
    }
    notifyListeners();
  }

  void tapTank(double normX, double normY) {
    engine.injectBurstAt(normX, normY);
    notifyListeners();
  }

  void dragTank(
    double normX,
    double normY,
    double deltaNormX,
    double deltaNormY,
  ) {
    engine.applyCurrentDrag(normX, normY, deltaNormX, deltaNormY);
    notifyListeners();
  }

  bool triggerUltrasonicPulse() {
    final ok = engine.activateUltrasonicPulse();
    if (ok) {
      notifyListeners();
    }
    return ok;
  }

  bool upgradeGenerator(BubbleEnergyType type) {
    final wasLocked = generatorLevel(type) == 0;
    final ok = engine.upgradeGenerator(type);
    if (ok) {
      _highlightedGenerator = type;
      if (wasLocked) {
        final spec = BubbleGeneratorCatalog.of(type);
        _showBanner(strings.generatorUnlockedToast(spec.name(isArabic)));
      }
      unawaited(persistNow());
      notifyListeners();
    }
    return ok;
  }

  bool upgradeSparger() {
    final ok = engine.upgradeSparger();
    if (ok) {
      unawaited(persistNow());
      notifyListeners();
    }
    return ok;
  }

  bool upgradeNozzlePower() {
    final ok = engine.upgradeNozzlePower();
    if (ok) {
      unawaited(persistNow());
      notifyListeners();
    }
    return ok;
  }

  bool upgradeSmartGas() {
    final ok = engine.upgradeSmartGas();
    if (ok) {
      unawaited(persistNow());
      notifyListeners();
    }
    return ok;
  }

  bool selectOrUnlockStage(int index) {
    final wasLocked = index > engine.highestUnlockedStage;
    final ok = engine.unlockOrSelectStage(index);
    if (ok) {
      if (wasLocked) {
        final stage = LabStageCatalog.at(index);
        _showBanner(strings.stageUnlockedToast(stage.name(isArabic)));
      }
      unawaited(persistNow());
      notifyListeners();
    }
    return ok;
  }

  void selectGeneratorHighlight(BubbleEnergyType? type) {
    _highlightedGenerator = type;
    notifyListeners();
  }

  void toggleLanguage() {
    engine.isArabic = !engine.isArabic;
    unawaited(persistNow());
    notifyListeners();
  }

  Future<void> resetGame() async {
    engine.resetProgress();
    _highlightedGenerator = null;
    await _repository.clear();
    engine.injectBurstAt(0.24, 0.85);
    notifyListeners();
  }

  Future<void> persistNow() async {
    await _repository.save(engine.toSnapshot());
  }

  void _showBanner(String message) {
    _statusBanner = message;
    _bannerTimer?.cancel();
    _bannerTimer = Timer(const Duration(seconds: 3), () {
      _statusBanner = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    unawaited(persistNow());
    super.dispose();
  }
}
