import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/core/energy_formatter.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Top laboratory HUD showing live Joules, Watts/s, unlocked count, and quick tools.
class HudHeaderBar extends StatelessWidget {
  const HudHeaderBar({
    super.key,
    required this.viewModel,
    required this.onOpenStages,
    required this.onOpenEncyclopedia,
    required this.onRequestReset,
  });

  final BubbleLabViewModel viewModel;
  final VoidCallback onOpenStages;
  final VoidCallback onOpenEncyclopedia;
  final VoidCallback onRequestReset;

  @override
  Widget build(BuildContext context) {
    final strings = viewModel.strings;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.panelSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.subtleBorder),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          // Brand & Live Energy Counters
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.aquaPrimary, Color(0xFF0284C7)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.aquaPrimary.withValues(alpha: 0.25),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.bubble_chart_rounded,
                  color: Color(0xFF031824),
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.appTitle,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${viewModel.unlockedGeneratorCount}/9 • ${viewModel.currentStage.name(viewModel.isArabic)}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Live Scientific Gauges (Joules + Watts)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _MetricChip(
                key: const Key('energy_readout'),
                label: strings.energyLabel,
                value: EnergyFormatter.formatJoules(viewModel.energy),
                color: AppTheme.aquaPrimary,
                icon: Icons.bolt_rounded,
              ),
              _MetricChip(
                key: const Key('power_readout'),
                label: strings.powerOutputLabel,
                value: EnergyFormatter.formatWatts(viewModel.currentPowerWatts),
                color: AppTheme.emeraldEnergy,
                icon: Icons.speed_rounded,
              ),
            ],
          ),

          // Action Controls: Stages, Encyclopedia, AR/EN, Reset
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ActionPill(
                key: const Key('stages_button'),
                icon: Icons.layers_rounded,
                label: strings.stagesButton,
                color: AppTheme.amberPower,
                onTap: onOpenStages,
              ),
              _ActionPill(
                key: const Key('encyclopedia_button'),
                icon: Icons.menu_book_rounded,
                label: strings.encyclopediaButton,
                color: AppTheme.skyAccent,
                onTap: onOpenEncyclopedia,
              ),
              _IconMiniButton(
                key: const Key('language_toggle_button'),
                tooltip: viewModel.isArabic ? 'English' : 'العربية',
                onTap: viewModel.toggleLanguage,
                child: Text(
                  viewModel.isArabic ? 'EN' : 'ع',
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _IconMiniButton(
                key: const Key('reset_button'),
                tooltip: strings.resetButton,
                onTap: onRequestReset,
                child: const Icon(
                  Icons.restart_alt_rounded,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconMiniButton extends StatelessWidget {
  const _IconMiniButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.cardSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.subtleBorder),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
