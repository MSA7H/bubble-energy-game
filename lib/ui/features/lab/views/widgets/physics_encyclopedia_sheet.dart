import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/core/energy_formatter.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Scientific encyclopedia detailing all 9 bubble-in-water energy mechanisms,
/// their physical equations, real-world research context, and live stats.
class PhysicsEncyclopediaSheet extends StatelessWidget {
  const PhysicsEncyclopediaSheet({
    super.key,
    required this.viewModel,
    this.initialFocus,
  });

  final BubbleLabViewModel viewModel;
  final BubbleGeneratorSpec? initialFocus;

  @override
  Widget build(BuildContext context) {
    final strings = viewModel.strings;
    final isAr = viewModel.isArabic;

    // Put focused item first if user opened info on a specific generator
    final orderedSpecs = [...BubbleGeneratorCatalog.all];
    if (initialFocus != null) {
      orderedSpecs.remove(initialFocus);
      orderedSpecs.insert(0, initialFocus!);
    }

    final maxHeight = (MediaQuery.sizeOf(context).height * 0.84).clamp(
      320.0,
      680.0,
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
                    Icons.menu_book_rounded,
                    color: AppTheme.skyAccent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.encyclopediaTitle,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          strings.encyclopediaSubtitle,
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
                itemCount: orderedSpecs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final spec = orderedSpecs[index];
                  final level = viewModel.generatorLevel(spec.type);
                  final produced = viewModel.generatorProduced(spec.type);
                  final isHighlighted = initialFocus?.type == spec.type;

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isHighlighted
                            ? spec.accentColor
                            : spec.accentColor.withValues(alpha: 0.35),
                        width: isHighlighted ? 1.6 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: spec.accentColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                spec.icon,
                                color: spec.accentColor,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${spec.order}. ${spec.name(isAr)}',
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${spec.code} • ${level > 0 ? strings.levelLabel(level) : strings.lockedStageLabel}',
                                    style: TextStyle(
                                      color: spec.accentColor,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.abyssBg,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: spec.accentColor.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                              ),
                              child: Text(
                                spec.formula,
                                style: TextStyle(
                                  color: spec.accentColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          strings.physicsPrincipleLabel,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          spec.science(isAr),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 12.5,
                            height: 1.48,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.realWorldLabel,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          spec.realWorld(isAr),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            height: 1.42,
                          ),
                        ),
                        if (produced > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${strings.producedLabel}: ${EnergyFormatter.formatJoules(produced)}',
                            style: const TextStyle(
                              color: AppTheme.emeraldEnergy,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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
  }
}
