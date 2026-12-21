import 'package:bubble_energy_game/data/repositories/game_progress_repository.dart';
import 'package:bubble_energy_game/domain/models/game_snapshot.dart';
import 'package:bubble_energy_game/main.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _InMemoryRepository extends GameProgressRepository {
  GameSnapshot _snapshot = GameSnapshot.initial();

  @override
  Future<GameSnapshot> load() async => _snapshot;

  @override
  Future<void> save(GameSnapshot snapshot) async {
    _snapshot = snapshot;
  }

  @override
  Future<void> clear() async {
    _snapshot = GameSnapshot.initial();
  }
}

Future<void> _pumpFrames(WidgetTester tester, {int count = 12}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  testWidgets(
    'HydroBubbleApp renders Arabic UI on wide layout, toggles EN, and opens sheets',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final viewModel = BubbleLabViewModel(repository: _InMemoryRepository());
      await tester.pumpWidget(HydroBubbleApp(viewModel: viewModel));
      await _pumpFrames(tester, count: 4);

      // Default Arabic UI renders title and live readouts
      expect(find.text('مختبر طاقة الفقاعات'), findsOneWidget);
      expect(find.byKey(const Key('energy_readout')), findsOneWidget);
      expect(find.byKey(const Key('power_readout')), findsOneWidget);
      expect(find.byKey(const Key('ultrasonic_pulse_button')), findsOneWidget);

      // Switch language to English
      await tester.tap(find.byKey(const Key('language_toggle_button')));
      await _pumpFrames(tester, count: 3);
      expect(find.text('HydroBubble Energy Lab'), findsOneWidget);

      // Open Physics Encyclopedia sheet and verify it slides onscreen cleanly
      await tester.tap(find.byKey(const Key('encyclopedia_button')));
      await _pumpFrames(tester, count: 14);
      expect(find.text('Bubble Energy Physics Encyclopedia'), findsOneWidget);

      // Dismiss sheet
      await tester.tap(find.byIcon(Icons.close_rounded));
      await _pumpFrames(tester, count: 14);
      expect(find.text('Bubble Energy Physics Encyclopedia'), findsNothing);

      // Switch to Nozzles & Gas tab
      await tester.tap(find.byKey(const Key('tab_nozzles')));
      await _pumpFrames(tester, count: 3);
      expect(find.byKey(const Key('upgrade_sparger')), findsOneWidget);

      // Switch to Synergies tab
      await tester.tap(find.byKey(const Key('tab_synergies')));
      await _pumpFrames(tester, count: 3);
      expect(find.text('Vortex Wake Harvest'), findsOneWidget);
    },
  );

  testWidgets('HydroBubbleApp adapts cleanly to compact mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final viewModel = BubbleLabViewModel(repository: _InMemoryRepository());
    await tester.pumpWidget(HydroBubbleApp(viewModel: viewModel));
    await _pumpFrames(tester, count: 6);

    expect(find.text('مختبر طاقة الفقاعات'), findsOneWidget);
    expect(find.byKey(const Key('stages_button')), findsOneWidget);

    // Open Stages sheet on mobile viewport
    await tester.tap(find.byKey(const Key('stages_button')));
    await _pumpFrames(tester, count: 14);
    expect(find.text('المفاعلات والمراحل المائية (5)'), findsOneWidget);
  });
}
