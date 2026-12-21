import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/domain/models/lab_stage.dart';
import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/core/energy_formatter.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet displaying all 5 progressive aquatic lab stages and their fluid parameters.
class StageSelectorSheet extends StatelessWidget {
  const StageSelectorSheet({super.key, required this.viewModel});

  final BubbleLabViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final strings = viewModel.strings;
        final isAr = viewModel.isArabic;

        final maxHeight = (MediaQuery.sizeOf(context).height * 0.82).clamp(
          320.0,
          620.0,
        );

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.layers_rounded,
                        color: AppTheme.amberPower,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.stagesSheetTitle,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              strings.stagesSheetSubtitle,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    shrinkWrap: true,
                    itemCount: LabStageCatalog.all.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final stage = LabStageCatalog.all[index];
                      final isCurrent = viewModel.currentStageIndex == index;
                      final isUnlocked =
                          index <= viewModel.highestUnlockedStage;
                      final isNextUnlockable =
                          index == viewModel.highestUnlockedStage + 1;
                      final canAfford =
                          isNextUnlockable &&
                          viewModel.energy >= stage.unlockCost;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              stage.topWaterColor.withValues(alpha: 0.72),
                              stage.deepWaterColor.withValues(alpha: 0.92),
                            ],
                          ),
                          border: Border.all(
                            color: isCurrent
                                ? stage.causticColor
                                : AppTheme.subtleBorder,
                            width: isCurrent ? 1.8 : 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${index + 1}. ${stage.name(isAr)}',
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stage.causticColor.withValues(
                                      alpha: 0.18,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: stage.causticColor.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    '×${stage.globalMultiplier.toStringAsFixed(1)}',
                                    style: TextStyle(
                                      color: stage.causticColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stage.subtitle(isAr),
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _ParamBadge(
                                  text:
                                      '${stage.pressureAtm.toStringAsFixed(1)} ATM',
                                ),
                                _ParamBadge(text: '${stage.temperatureC} °C'),
                                _ParamBadge(text: '${stage.salinityPpt} ppt'),
                                if (stage.boostedTypes.length <= 3)
                                  for (final t in stage.boostedTypes)
                                    _ParamBadge(
                                      text:
                                          '${BubbleGeneratorCatalog.of(t).code} ×${stage.boostFactor.toStringAsFixed(2)}',
                                      highlight: stage.causticColor,
                                    ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FilledButton(
                                key: Key('stage_action_$index'),
                                onPressed: isCurrent
                                    ? null
                                    : (isUnlocked || canAfford)
                                    ? () {
                                        viewModel.selectOrUnlockStage(index);
                                      }
                                    : null,
                                style: FilledButton.styleFrom(
                                  backgroundColor: isUnlocked
                                      ? stage.causticColor
                                      : AppTheme.amberPower,
                                  foregroundColor: const Color(0xFF04141F),
                                  disabledBackgroundColor: isCurrent
                                      ? AppTheme.emeraldEnergy.withValues(
                                          alpha: 0.22,
                                        )
                                      : AppTheme.cardElevated,
                                  disabledForegroundColor: isCurrent
                                      ? AppTheme.emeraldEnergy
                                      : AppTheme.textMuted,
                                ),
                                child: Text(
                                  isCurrent
                                      ? strings.activeStageBadge
                                      : isUnlocked
                                      ? strings.selectStageLabel
                                      : isNextUnlockable
                                      ? '${strings.unlockLabel} • ${EnergyFormatter.formatJoules(stage.unlockCost)}'
                                      : strings.lockedStageLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ParamBadge extends StatelessWidget {
  const _ParamBadge({required this.text, this.highlight});

  final String text;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight ?? AppTheme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.abyssBg.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
