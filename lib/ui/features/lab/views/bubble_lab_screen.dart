import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:bubble_energy_game/ui/features/lab/views/widgets/generator_deck.dart';
import 'package:bubble_energy_game/ui/features/lab/views/widgets/hud_header_bar.dart';
import 'package:bubble_energy_game/ui/features/lab/views/widgets/hydro_tank_canvas.dart';
import 'package:bubble_energy_game/ui/features/lab/views/widgets/physics_encyclopedia_sheet.dart';
import 'package:bubble_energy_game/ui/features/lab/views/widgets/stage_selector_sheet.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Main adaptive HydroBubble Energy Lab screen supporting both mobile Android and wide Web/Desktop.
class BubbleLabScreen extends StatefulWidget {
  const BubbleLabScreen({super.key, required this.viewModel});

  final BubbleLabViewModel viewModel;

  @override
  State<BubbleLabScreen> createState() => _BubbleLabScreenState();
}

class _BubbleLabScreenState extends State<BubbleLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  static const double _wideBreakpoint = 840.0;

  @override
  void initState() {
    super.initState();
    widget.viewModel.initialize();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt > 0) {
      widget.viewModel.tick(dt);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _openStagesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.panelSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Directionality(
        textDirection: widget.viewModel.isArabic
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: StageSelectorSheet(viewModel: widget.viewModel),
      ),
    );
  }

  void _openEncyclopediaSheet([BubbleGeneratorSpec? focus]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.panelSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Directionality(
        textDirection: widget.viewModel.isArabic
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: PhysicsEncyclopediaSheet(
          viewModel: widget.viewModel,
          initialFocus: focus,
        ),
      ),
    );
  }

  Future<void> _confirmReset() async {
    final strings = widget.viewModel.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: widget.viewModel.isArabic
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: AlertDialog(
            backgroundColor: AppTheme.panelSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppTheme.subtleBorder),
            ),
            title: Text(strings.resetDialogTitle),
            content: Text(
              strings.resetDialogBody,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(strings.cancelLabel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.coralHeat,
                  foregroundColor: const Color(0xFF1A070B),
                ),
                child: Text(strings.confirmResetLabel),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed == true) {
      await widget.viewModel.resetGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        return Directionality(
          textDirection: vm.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    HudHeaderBar(
                      viewModel: vm,
                      onOpenStages: _openStagesSheet,
                      onOpenEncyclopedia: () => _openEncyclopediaSheet(),
                      onRequestReset: _confirmReset,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth >= _wideBreakpoint) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: HydroTankCanvas(viewModel: vm),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: (constraints.maxWidth * 0.38).clamp(
                                    370.0,
                                    460.0,
                                  ),
                                  child: GeneratorDeck(
                                    viewModel: vm,
                                    onInspectGenerator: _openEncyclopediaSheet,
                                  ),
                                ),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              Expanded(
                                flex: 5,
                                child: HydroTankCanvas(viewModel: vm),
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                flex: 5,
                                child: GeneratorDeck(
                                  viewModel: vm,
                                  onInspectGenerator: _openEncyclopediaSheet,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
