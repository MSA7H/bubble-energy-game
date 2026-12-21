import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/domain/models/synergy_bonus.dart';
import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/core/energy_formatter.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Engineering control deck with 3 tabs: 9 Bubble Generators, Nozzles & Smart Gas, and Synergies.
class GeneratorDeck extends StatefulWidget {
  const GeneratorDeck({
    super.key,
    required this.viewModel,
    required this.onInspectGenerator,
  });

  final BubbleLabViewModel viewModel;
  final ValueChanged<BubbleGeneratorSpec> onInspectGenerator;

  @override
  State<GeneratorDeck> createState() => _GeneratorDeckState();
}

class _GeneratorDeckState extends State<GeneratorDeck> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final strings = vm.strings;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.panelSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.subtleBorder),
      ),
      child: Column(
        children: [
          // Segmented tab header
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Row(
              children: [
                _DeckTabButton(
                  key: const Key('tab_generators'),
                  label: strings.tabGenerators,
                  icon: Icons.precision_manufacturing_rounded,
                  selected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                const SizedBox(width: 6),
                _DeckTabButton(
                  key: const Key('tab_nozzles'),
                  label: strings.tabNozzles,
                  icon: Icons.air_rounded,
                  selected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
                const SizedBox(width: 6),
                _DeckTabButton(
                  key: const Key('tab_synergies'),
                  label:
                      '${strings.tabSynergies} (${vm.activeSynergies.length}/${SynergyCatalog.all.length})',
                  icon: Icons.hub_rounded,
                  selected: _selectedTab == 2,
                  onTap: () => setState(() => _selectedTab = 2),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: switch (_selectedTab) {
              0 => _buildGeneratorsList(vm),
              1 => _buildNozzlesList(vm),
              _ => _buildSynergiesList(vm),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratorsList(BubbleLabViewModel vm) {
    final strings = vm.strings;
    return ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: BubbleGeneratorCatalog.all.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final spec = BubbleGeneratorCatalog.all[index];
        final level = vm.generatorLevel(spec.type);
        final cost = spec.upgradeCost(level);
        final stageLocked = vm.highestUnlockedStage < spec.minStageIndex;
        final canAfford = !stageLocked && vm.energy >= cost;
        final synergyMult = SynergyCatalog.combinedMultiplierFor(
          spec.type,
          vm.engine.generatorLevels,
        );
        final stageBoosted = vm.currentStage.boostedTypes.contains(spec.type);
        final produced = vm.generatorProduced(spec.type);

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => vm.selectGeneratorHighlight(spec.type),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: level > 0
                  ? AppTheme.cardSurface
                  : AppTheme.cardSurface.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: vm.highlightedGenerator == spec.type
                    ? spec.accentColor
                    : level > 0
                    ? spec.accentColor.withValues(alpha: 0.34)
                    : AppTheme.subtleBorder,
                width: vm.highlightedGenerator == spec.type ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: spec.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: spec.accentColor.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Icon(spec.icon, color: spec.accentColor, size: 21),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${spec.order}. ${spec.name(vm.isArabic)}',
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                                tooltip: strings.encyclopediaButton,
                                icon: const Icon(
                                  Icons.info_outline_rounded,
                                  size: 18,
                                  color: AppTheme.textSecondary,
                                ),
                                onPressed: () =>
                                    widget.onInspectGenerator(spec),
                              ),
                            ],
                          ),
                          Text(
                            spec.tagline(vm.isArabic),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniTag(
                      text: spec.formula,
                      color: AppTheme.textSecondary,
                      monospace: true,
                    ),
                    if (level > 0)
                      _MiniTag(
                        text: strings.levelLabel(level),
                        color: spec.accentColor,
                      ),
                    if (stageBoosted)
                      _MiniTag(
                        text:
                            'Stage ×${vm.currentStage.boostFactor.toStringAsFixed(2)}',
                        color: AppTheme.amberPower,
                      ),
                    if (synergyMult > 1.01)
                      _MiniTag(
                        text: 'Synergy ×${synergyMult.toStringAsFixed(2)}',
                        color: AppTheme.emeraldEnergy,
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level > 0
                                ? '${EnergyFormatter.formatJoules(spec.energyPerHit(level))} ${strings.perHitLabel} • ${EnergyFormatter.formatWatts(spec.passiveWatts(level))}'
                                : '${EnergyFormatter.formatJoules(spec.baseEnergyPerHit)} ${strings.perHitLabel}',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (produced > 0)
                            Text(
                              '${strings.producedLabel}: ${EnergyFormatter.formatJoules(produced)}',
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: Key('upgrade_${spec.type.name}'),
                      onPressed: canAfford
                          ? () => vm.upgradeGenerator(spec.type)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: canAfford
                            ? spec.accentColor
                            : AppTheme.cardElevated,
                        foregroundColor: const Color(0xFF04141F),
                        disabledBackgroundColor: AppTheme.cardElevated
                            .withValues(alpha: 0.7),
                        disabledForegroundColor: AppTheme.textMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        stageLocked
                            ? strings.requiresStage(spec.minStageIndex + 1)
                            : '${level == 0 ? strings.unlockLabel : strings.upgradeLabel} • ${EnergyFormatter.formatJoules(cost)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNozzlesList(BubbleLabViewModel vm) {
    final strings = vm.strings;
    final items = [
      (
        key: const Key('upgrade_sparger'),
        icon: Icons.blur_on_rounded,
        color: AppTheme.aquaPrimary,
        title: strings.spargerTitle,
        desc: strings.spargerDesc,
        stat:
            '${vm.engine.autoBubblesPerSecond.toStringAsFixed(1)} ${strings.bubblesCountLabel}/s',
        level: vm.engine.spargerLevel,
        cost: vm.engine.spargerUpgradeCost,
        onUpgrade: vm.upgradeSparger,
      ),
      (
        key: const Key('upgrade_nozzle'),
        icon: Icons.touch_app_rounded,
        color: AppTheme.skyAccent,
        title: strings.nozzleTitle,
        desc: strings.nozzleDesc,
        stat:
            '×${(1.18 + (vm.engine.nozzlePowerLevel - 1) * 0.08).toStringAsFixed(2)} Tap Bonus',
        level: vm.engine.nozzlePowerLevel,
        cost: vm.engine.nozzleUpgradeCost,
        onUpgrade: vm.upgradeNozzlePower,
      ),
      (
        key: const Key('upgrade_smart_gas'),
        icon: Icons.science_rounded,
        color: AppTheme.emeraldEnergy,
        title: strings.smartGasTitle,
        desc: strings.smartGasDesc,
        stat:
            '${(vm.engine.smartGasLevel * 14).clamp(0, 78)}% H₂ / Vapor / Ferro / Sonic',
        level: vm.engine.smartGasLevel,
        cost: vm.engine.smartGasUpgradeCost,
        onUpgrade: vm.upgradeSmartGas,
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(10),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        final canAfford = vm.energy >= item.cost;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: item.color.withValues(alpha: 0.35)),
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
                      color: item.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.icon, color: item.color, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.desc,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MiniTag(
                      text: '${strings.levelLabel(item.level)} • ${item.stat}',
                      color: item.color,
                    ),
                    FilledButton(
                      key: item.key,
                      onPressed: canAfford ? item.onUpgrade : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: canAfford
                            ? item.color
                            : AppTheme.cardElevated,
                        foregroundColor: const Color(0xFF04141F),
                        disabledBackgroundColor: AppTheme.cardElevated,
                        disabledForegroundColor: AppTheme.textMuted,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        '${strings.upgradeLabel} • ${EnergyFormatter.formatJoules(item.cost)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSynergiesList(BubbleLabViewModel vm) {
    final strings = vm.strings;

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            vm.activeSynergies.isEmpty
                ? strings.noSynergiesHint
                : strings.activeSynergiesTitle,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
        for (final synergy in SynergyCatalog.all) ...[
          Builder(
            builder: (context) {
              final active = synergy.isActive(vm.engine.generatorLevels);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: active
                      ? AppTheme.cardSurface
                      : AppTheme.cardSurface.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active
                        ? synergy.color.withValues(alpha: 0.65)
                        : AppTheme.subtleBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          active
                              ? Icons.check_circle_rounded
                              : Icons.lock_outline_rounded,
                          size: 18,
                          color: active ? synergy.color : AppTheme.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            synergy.name(vm.isArabic),
                            style: TextStyle(
                              color: active
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _MiniTag(
                          text: '×${synergy.multiplier.toStringAsFixed(2)}',
                          color: active ? synergy.color : AppTheme.textMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      synergy.description(vm.isArabic),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final req in synergy.requiredTypes)
                          _MiniTag(
                            text: BubbleGeneratorCatalog.of(req)
                                .name(vm.isArabic),
                            color: vm.generatorLevel(req) > 0
                                ? BubbleGeneratorCatalog.of(req).accentColor
                                : AppTheme.textMuted,
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _DeckTabButton extends StatelessWidget {
  const _DeckTabButton({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppTheme.cardElevated : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: selected
                    ? AppTheme.aquaPrimary.withValues(alpha: 0.55)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected
                      ? AppTheme.aquaPrimary
                      : AppTheme.textSecondary,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.text,
    required this.color,
    this.monospace = false,
  });

  final String text;
  final Color color;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          fontFamily: monospace ? 'monospace' : null,
        ),
      ),
    );
  }
}
