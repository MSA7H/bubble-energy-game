import 'dart:math' as math;

import 'package:bubble_energy_game/domain/models/bubble_energy_type.dart';
import 'package:bubble_energy_game/domain/models/bubble_particle.dart';
import 'package:bubble_energy_game/domain/models/energy_effect.dart';
import 'package:bubble_energy_game/domain/simulation/bubble_physics_engine.dart';
import 'package:bubble_energy_game/ui/core/app_theme.dart';
import 'package:bubble_energy_game/ui/features/lab/view_models/bubble_lab_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive underwater physics tank rendering all 9 live bubble generators.
class HydroTankCanvas extends StatefulWidget {
  const HydroTankCanvas({super.key, required this.viewModel});

  final BubbleLabViewModel viewModel;

  @override
  State<HydroTankCanvas> createState() => _HydroTankCanvasState();
}

class _HydroTankCanvasState extends State<HydroTankCanvas> {
  Offset? _lastPanPos;

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final strings = vm.strings;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: vm.isOverdriveActive
                    ? AppTheme.aquaPrimary.withValues(alpha: 0.75)
                    : AppTheme.subtleBorder,
                width: vm.isOverdriveActive ? 1.8 : 1.2,
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    if (size.width <= 0 || size.height <= 0) return;
                    vm.tapTank(
                      details.localPosition.dx / size.width,
                      details.localPosition.dy / size.height,
                    );
                  },
                  onPanStart: (details) {
                    _lastPanPos = details.localPosition;
                    if (size.width <= 0 || size.height <= 0) return;
                    vm.tapTank(
                      details.localPosition.dx / size.width,
                      details.localPosition.dy / size.height,
                    );
                  },
                  onPanUpdate: (details) {
                    if (size.width <= 0 || size.height <= 0) return;
                    final prev = _lastPanPos ?? details.localPosition;
                    final dx =
                        (details.localPosition.dx - prev.dx) / size.width;
                    final dy =
                        (details.localPosition.dy - prev.dy) / size.height;
                    _lastPanPos = details.localPosition;
                    vm.dragTank(
                      details.localPosition.dx / size.width,
                      details.localPosition.dy / size.height,
                      dx,
                      dy,
                    );
                  },
                  onPanEnd: (_) => _lastPanPos = null,
                  child: CustomPaint(
                    painter: _HydroTankPainter(
                      engine: vm.engine,
                      highlightedType: vm.highlightedGenerator,
                    ),
                    size: Size.infinite,
                  ),
                ),

                // Top floating telemetry overlays (Stage chip + Resonance Combo)
                Positioned(
                  top: 10,
                  left: 12,
                  right: 12,
                  child: IgnorePointer(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _TankBadge(
                          icon: Icons.water_drop_rounded,
                          color: vm.currentStage.causticColor,
                          text:
                              '${vm.currentStage.name(vm.isArabic)} • ${vm.currentStage.pressureAtm.toStringAsFixed(1)} ATM',
                        ),
                        if (vm.resonanceCombo > 1.05)
                          _TankBadge(
                            icon: Icons.graphic_eq_rounded,
                            color: const Color(0xFFFACC15),
                            text:
                                '${strings.resonanceLabel} ×${vm.resonanceCombo.toStringAsFixed(2)}',
                          ),
                      ],
                    ),
                  ),
                ),

                // Status toast banner for newly unlocked generators or stages
                if (vm.statusBanner != null)
                  Positioned(
                    top: 48,
                    left: 16,
                    right: 16,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.panelSurface.withValues(
                              alpha: 0.92,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppTheme.emeraldEnergy.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                          child: Text(
                            vm.statusBanner!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Bottom interactive bar: Hint + Ultrasonic Overdrive Pulse trigger
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Row(
                    children: [
                      Expanded(
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.abyssBg.withValues(alpha: 0.58),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              strings.tapDragHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _UltrasonicPulseButton(viewModel: vm),
                    ],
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

class _TankBadge extends StatelessWidget {
  const _TankBadge({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.abyssBg.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _UltrasonicPulseButton extends StatelessWidget {
  const _UltrasonicPulseButton({required this.viewModel});

  final BubbleLabViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final strings = viewModel.strings;
    final active = viewModel.isOverdriveActive;
    final ready = viewModel.overdriveCharge >= 1.0 && !active;
    final progress = active
        ? (viewModel.overdriveRemaining / 6.0).clamp(0.0, 1.0)
        : viewModel.overdriveCharge;

    final label = active
        ? strings.ultrasonicActive(viewModel.overdriveRemaining.ceil())
        : ready
        ? strings.ultrasonicReady
        : '${strings.ultrasonicCharging} ${(progress * 100).round()}%';

    final borderColor = active
        ? const Color(0xFFFACC15)
        : ready
        ? AppTheme.aquaPrimary
        : AppTheme.subtleBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('ultrasonic_pulse_button'),
        borderRadius: BorderRadius.circular(999),
        onTap: ready ? viewModel.triggerUltrasonicPulse : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: ready || active
                ? LinearGradient(
                    colors: active
                        ? const [Color(0xFFD97706), Color(0xFFF59E0B)]
                        : const [Color(0xFF0284C7), Color(0xFF06B6D4)],
                  )
                : null,
            color: ready || active
                ? null
                : AppTheme.panelSurface.withValues(alpha: 0.85),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: ready || active
                ? [
                    BoxShadow(
                      color: borderColor.withValues(alpha: 0.35),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                active ? Icons.flash_on_rounded : Icons.radar_rounded,
                size: 16,
                color: ready || active
                    ? const Color(0xFF031824)
                    : AppTheme.aquaPrimary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: ready || active
                      ? const Color(0xFF031824)
                      : AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HydroTankPainter extends CustomPainter {
  _HydroTankPainter({required this.engine, required this.highlightedType});

  final BubblePhysicsEngine engine;
  final BubbleEnergyType? highlightedType;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final stage = engine.currentStage;
    final t = engine.simulationTime;
    final waterTop = size.height * 0.075;

    // 1. Air headspace above water surface
    final headspacePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF071A26), Color(0xFF0D2D40)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, waterTop + 8));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, waterTop + 8),
      headspacePaint,
    );

    // 2. Main water column gradient
    final waterRect = Rect.fromLTWH(
      0,
      waterTop,
      size.width,
      size.height - waterTop,
    );
    final waterPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          stage.topWaterColor,
          stage.midWaterColor,
          stage.deepWaterColor,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(waterRect);
    canvas.drawRect(waterRect, waterPaint);

    // 3. Animated volumetric underwater light caustics
    _paintLightCaustics(canvas, size, waterTop, t, stage.causticColor);

    // 4. Overdrive ultrasonic standing wave shimmer
    if (engine.isOverdriveActive) {
      _paintOverdriveWaves(canvas, size, waterTop, t);
    }

    // 5. Subtle lab depth measurement ticks on left & right walls
    _paintDepthRuler(canvas, size, waterTop);

    // 6. Bottom diffuser sparger manifold & geothermal vents
    _paintSpargerFloor(canvas, size, t);

    // 7. Animated water surface wave crest
    _paintWaterSurface(canvas, size, waterTop, t, stage.causticColor);

    // 8. All 9 bubble-energy generators (unlocked live machines + subtle locked outlines)
    for (final spec in BubbleGeneratorCatalog.all) {
      final level = engine.generatorLevels[spec.type] ?? 0;
      final center = Offset(spec.zoneX * size.width, spec.zoneY * size.height);
      final r = spec.zoneRadius * math.min(size.width, size.height) * 0.72;
      final isHighlighted = highlightedType == spec.type;

      if (level > 0) {
        _paintActiveGenerator(
          canvas: canvas,
          spec: spec,
          level: level,
          center: center,
          radius: r,
          t: t,
          highlighted: isHighlighted,
        );
      } else if (engine.highestUnlockedStage >= spec.minStageIndex) {
        _paintBlueprintSlot(canvas, spec, center, r * 0.72, isHighlighted);
      }
    }

    // 9. Rising luminous bubbles
    for (final bubble in engine.bubbles) {
      _paintBubble(canvas, size, bubble);
    }

    // 10. Ephemeral energy effects (flashes, shockwaves, arcs, floating numbers)
    for (final effect in engine.effects) {
      _paintEffect(canvas, size, effect);
    }
  }

  void _paintLightCaustics(
    Canvas canvas,
    Size size,
    double waterTop,
    double t,
    Color causticColor,
  ) {
    for (var i = 0; i < 5; i++) {
      final sway = math.sin(t * 0.55 + i * 1.35) * size.width * 0.04;
      final topX = size.width * (0.12 + i * 0.19) + sway;
      final widthTop = size.width * 0.055;
      final widthBottom = size.width * 0.14;

      final rayPath = Path()
        ..moveTo(topX - widthTop / 2, waterTop)
        ..lineTo(topX + widthTop / 2, waterTop)
        ..lineTo(topX + widthBottom / 2 + size.width * 0.04, size.height * 0.85)
        ..lineTo(topX - widthBottom / 2 + size.width * 0.04, size.height * 0.85)
        ..close();

      final alpha = 0.035 + 0.02 * math.sin(t * 0.9 + i * 1.9);
      final paint = Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                causticColor.withValues(alpha: alpha),
                causticColor.withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromLTWH(0, waterTop, size.width, size.height * 0.8),
            );
      canvas.drawPath(rayPath, paint);
    }
  }

  void _paintOverdriveWaves(
    Canvas canvas,
    Size size,
    double waterTop,
    double t,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppTheme.aquaPrimary.withValues(alpha: 0.22);

    for (var i = 0; i < 4; i++) {
      final y =
          waterTop +
          ((t * 140 + i * (size.height / 4)) % (size.height - waterTop));
      final path = Path()..moveTo(0, y);
      for (var x = 0.0; x <= size.width; x += 22) {
        final dy = math.sin(x * 0.045 + t * 8 + i) * 4.5;
        path.lineTo(x, y + dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  void _paintDepthRuler(Canvas canvas, Size size, double waterTop) {
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    for (var i = 1; i <= 5; i++) {
      final y = waterTop + (size.height - waterTop) * (i / 6.0);
      canvas.drawLine(Offset(6, y), Offset(14, y), tickPaint);
      canvas.drawLine(
        Offset(size.width - 14, y),
        Offset(size.width - 6, y),
        tickPaint,
      );
    }
  }

  void _paintSpargerFloor(Canvas canvas, Size size, double t) {
    final floorY = size.height * 0.965;
    final pipeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.06, floorY - 7, size.width * 0.88, 12),
      const Radius.circular(6),
    );
    final pipePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF17364A), Color(0xFF28556F), Color(0xFF17364A)],
      ).createShader(pipeRect.outerRect);
    canvas.drawRRect(pipeRect, pipePaint);

    // Diffuser pores glowing softly
    final hasThermal =
        (engine.generatorLevels[BubbleEnergyType.thermalSeebeck] ?? 0) > 0 ||
        engine.currentStage.temperatureC > 60;
    final poreColor = hasThermal
        ? const Color(0xFFFB923C)
        : engine.currentStage.causticColor;

    final ventCount = (5 + engine.spargerLevel).clamp(5, 11);
    for (var i = 0; i < ventCount; i++) {
      final frac = (i + 0.5) / ventCount;
      final vx = size.width * (0.10 + frac * 0.80);
      final pulse = 0.55 + 0.45 * math.sin(t * 3.8 + i * 0.9);
      canvas.drawCircle(
        Offset(vx, floorY - 5),
        3.2,
        Paint()..color = poreColor.withValues(alpha: 0.45 + 0.45 * pulse),
      );
    }
  }

  void _paintWaterSurface(
    Canvas canvas,
    Size size,
    double waterTop,
    double t,
    Color causticColor,
  ) {
    final path = Path()..moveTo(0, waterTop);
    for (var x = 0.0; x <= size.width; x += 14) {
      final wave =
          math.sin(x * 0.025 + t * 2.4) * 2.6 +
          math.cos(x * 0.055 - t * 1.7) * 1.4;
      path.lineTo(x, waterTop + wave);
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = causticColor.withValues(alpha: 0.72),
    );
  }

  void _paintBlueprintSlot(
    Canvas canvas,
    BubbleGeneratorSpec spec,
    Offset center,
    double radius,
    bool highlighted,
  ) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 1.8 : 1.0
      ..color = spec.accentColor.withValues(alpha: highlighted ? 0.55 : 0.18);
    canvas.drawCircle(center, radius, paint);

    _drawLabel(
      canvas,
      spec.code,
      center,
      spec.accentColor.withValues(alpha: highlighted ? 0.8 : 0.34),
      9.5,
    );
  }

  void _paintActiveGenerator({
    required Canvas canvas,
    required BubbleGeneratorSpec spec,
    required int level,
    required Offset center,
    required double radius,
    required double t,
    required bool highlighted,
  }) {
    // Subtle ambient aura behind active machine
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          spec.accentColor.withValues(alpha: highlighted ? 0.28 : 0.14),
          spec.accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.45));
    canvas.drawCircle(center, radius * 1.45, auraPaint);

    if (highlighted) {
      canvas.drawCircle(
        center,
        radius * 1.18,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = spec.accentColor.withValues(alpha: 0.75),
      );
    }

    switch (spec.type) {
      case BubbleEnergyType.buoyancyTurbine:
        _paintBuoyancyTurbine(canvas, center, radius, spec);
      case BubbleEnergyType.piezoelectricFlags:
        _paintPiezoFlags(canvas, center, radius, spec, t);
      case BubbleEnergyType.triboelectricTeng:
        _paintTengTube(canvas, center, radius, spec);
      case BubbleEnergyType.cavitationShock:
        _paintCavitationRing(canvas, center, radius, spec, t);
      case BubbleEnergyType.sonoluminescence:
        _paintSonoluminescenceCell(canvas, center, radius, spec, t);
      case BubbleEnergyType.mhdDynamo:
        _paintMhdDynamo(canvas, center, radius, spec, t);
      case BubbleEnergyType.thermalSeebeck:
        _paintThermalSeebeck(canvas, center, radius, spec);
      case BubbleEnergyType.hydrogenFuelCell:
        _paintHydrogenDome(canvas, center, radius, spec);
      case BubbleEnergyType.minnaertResonance:
        _paintMinnaertHarp(canvas, center, radius, spec);
    }

    // Crisp miniature code + level tag under each active generator
    _drawLabel(
      canvas,
      '${spec.code} • L$level',
      Offset(center.dx, center.dy + radius + 11),
      AppTheme.textPrimary.withValues(alpha: 0.85),
      9.5,
      bgColor: AppTheme.abyssBg.withValues(alpha: 0.65),
    );
  }

  void _paintBuoyancyTurbine(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
  ) {
    // Outer shroud ring
    canvas.drawCircle(
      c,
      r * 0.92,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = spec.accentColor.withValues(alpha: 0.72),
    );

    // Spinning 6 blades
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(engine.turbineAngle);
    final bladePaint = Paint()
      ..color = spec.accentColor.withValues(alpha: 0.88)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final a = i * (math.pi / 3);
      canvas.drawLine(
        Offset(math.cos(a) * r * 0.22, math.sin(a) * r * 0.22),
        Offset(math.cos(a) * r * 0.82, math.sin(a) * r * 0.82),
        bladePaint,
      );
    }
    canvas.restore();

    // Central generator hub
    canvas.drawCircle(c, r * 0.26, Paint()..color = const Color(0xFF0E2A3D));
    canvas.drawCircle(c, r * 0.16, Paint()..color = spec.accentColor);
  }

  void _paintPiezoFlags(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
    double t,
  ) {
    // Anchor bar at base
    canvas.drawLine(
      Offset(c.dx - r * 0.85, c.dy + r * 0.68),
      Offset(c.dx + r * 0.85, c.dy + r * 0.68),
      Paint()
        ..color = const Color(0xFF3A6A7C)
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

    final flex = engine.piezoFlex + math.sin(t * 2.8) * 0.14;
    for (var i = -1; i <= 1; i++) {
      final bx = c.dx + i * r * 0.52;
      final tipX = bx + flex * r * 0.55;
      final path = Path()
        ..moveTo(bx, c.dy + r * 0.64)
        ..quadraticBezierTo(bx + flex * r * 0.22, c.dy, tipX, c.dy - r * 0.72);

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..color = spec.accentColor.withValues(alpha: 0.9),
      );

      // Tip electrode bead
      canvas.drawCircle(
        Offset(tipX, c.dy - r * 0.72),
        3.0,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  void _paintTengTube(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
  ) {
    final tubeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: r * 0.92, height: r * 1.75),
      Radius.circular(r * 0.25),
    );
    canvas.drawRRect(
      tubeRect,
      Paint()
        ..color = spec.accentColor.withValues(
          alpha: 0.12 + engine.tengPulse * 0.28,
        ),
    );
    canvas.drawRRect(
      tubeRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = spec.accentColor.withValues(alpha: 0.85),
    );

    // Horizontal dielectric copper electrode bands
    final bandPaint = Paint()
      ..color = const Color(0xFFF59E0B).withValues(alpha: 0.82)
      ..strokeWidth = 3.0;
    for (final offsetY in [-0.45, 0.0, 0.45]) {
      final y = c.dy + r * offsetY;
      canvas.drawLine(
        Offset(c.dx - r * 0.52, y),
        Offset(c.dx + r * 0.52, y),
        bandPaint,
      );
    }
  }

  void _paintCavitationRing(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
    double t,
  ) {
    final pulse =
        0.78 + 0.22 * math.sin(t * 5.0) + engine.cavitationPulse * 0.22;
    canvas.drawCircle(
      c,
      r * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = spec.accentColor.withValues(alpha: 0.82),
    );

    // Acoustic focus arcs
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..color = spec.accentColor;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.54),
      -0.6,
      1.2,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.54),
      math.pi - 0.6,
      1.2,
      false,
      arcPaint,
    );

    // Focal implosion core
    canvas.drawCircle(
      c,
      r * 0.20 * pulse,
      Paint()
        ..color = spec.accentColor.withValues(
          alpha: (0.65 + engine.cavitationPulse * 0.35).clamp(0.0, 1.0),
        ),
    );
  }

  void _paintSonoluminescenceCell(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
    double t,
  ) {
    // Parabolic photovoltaic collector dish framing the focal star
    final dishPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = spec.accentColor;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.85),
      0.35,
      math.pi - 0.7,
      false,
      dishPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.85),
      math.pi + 0.35,
      math.pi - 0.7,
      false,
      dishPaint,
    );

    // Radiant sapphire star core
    final glow = (0.35 + engine.sonoFlashGlow * 0.65).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      r * (0.28 + engine.sonoFlashGlow * 0.35),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: glow),
            spec.accentColor.withValues(alpha: glow * 0.7),
            spec.accentColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.65)),
    );

    // Subtle 4-point star sparkle
    final starLen = r * (0.35 + 0.25 * math.sin(t * 6.0).abs());
    final starPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(c.dx - starLen, c.dy),
      Offset(c.dx + starLen, c.dy),
      starPaint,
    );
    canvas.drawLine(
      Offset(c.dx, c.dy - starLen),
      Offset(c.dx, c.dy + starLen),
      starPaint,
    );
  }

  void _paintMhdDynamo(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
    double t,
  ) {
    // Copper induction coil turns stacked vertically
    final coilPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = spec.accentColor;

    for (var i = -1; i <= 1; i++) {
      final oval = Rect.fromCenter(
        center: Offset(c.dx, c.dy + i * r * 0.38),
        width: r * 1.45,
        height: r * 0.42,
      );
      canvas.drawOval(oval, coilPaint);
    }

    // Pulsing magnetic flux field lines
    final fluxAlpha = (0.3 + engine.mhdFluxGlow * 0.65).clamp(0.0, 1.0);
    final fluxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFFFDE68A).withValues(alpha: fluxAlpha);
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: r * (1.85 + 0.1 * math.sin(t * 4)),
        height: r * 1.4,
      ),
      fluxPaint,
    );
  }

  void _paintThermalSeebeck(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
  ) {
    final plateWidth = r * 1.95;
    final plateHeight = r * 0.56;
    final rect = Rect.fromCenter(
      center: c,
      width: plateWidth,
      height: plateHeight,
    );

    // Top cool side (icy cyan) -> Bottom hot side (coral thermal glow)
    final gradPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF38BDF8),
          spec.accentColor.withValues(
            alpha: (0.78 + engine.thermalGlow * 0.22).clamp(0.0, 1.0),
          ),
        ],
      ).createShader(rect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      gradPaint,
    );

    // Cooling fins on top surface
    final finPaint = Paint()
      ..color = const Color(0xFF7DD3FC)
      ..strokeWidth = 2.4;
    for (var i = -3; i <= 3; i++) {
      final fx = c.dx + i * (plateWidth / 8);
      canvas.drawLine(
        Offset(fx, rect.top),
        Offset(fx, rect.top - r * 0.28),
        finPaint,
      );
    }
  }

  void _paintHydrogenDome(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
  ) {
    final domeRect = Rect.fromCircle(center: c, radius: r * 0.95);
    final domePath = Path()
      ..addArc(domeRect, math.pi, math.pi)
      ..close();

    // Fill gas level inside dome proportional to hydrogenDomeCharge
    canvas.save();
    canvas.clipPath(domePath);
    final fillHeight = r * 0.95 * (0.18 + engine.hydrogenDomeCharge * 0.82);
    canvas.drawRect(
      Rect.fromLTWH(c.dx - r, c.dy - r * 0.95, r * 2, fillHeight),
      Paint()..color = spec.accentColor.withValues(alpha: 0.45),
    );
    canvas.restore();

    canvas.drawPath(
      domePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = spec.accentColor,
    );

    _drawLabel(
      canvas,
      'H₂ ${(engine.hydrogenDomeCharge * 100).round()}%',
      Offset(c.dx, c.dy - r * 0.34),
      Colors.white,
      9.5,
    );
  }

  void _paintMinnaertHarp(
    Canvas canvas,
    Offset c,
    double r,
    BubbleGeneratorSpec spec,
  ) {
    // Concentric vibrating harmonic rings
    for (var i = 1; i <= 3; i++) {
      final wave = math.sin(engine.resonanceWavePhase - i * 1.1) * 0.08;
      final ringR = r * (0.30 * i + wave);
      canvas.drawCircle(
        c,
        ringR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 - i * 0.35
          ..color = spec.accentColor.withValues(alpha: 0.92 - i * 0.18),
      );
    }

    // Center acoustic tuning bar
    canvas.drawCircle(c, r * 0.15, Paint()..color = spec.accentColor);
  }

  void _paintBubble(Canvas canvas, Size size, BubbleParticle bubble) {
    final center = Offset(bubble.x * size.width, bubble.y * size.height);
    final r = bubble.radius * math.min(size.width, size.height);

    final tint = switch (bubble.kind) {
      BubbleKind.air => const Color(0xFFBAE6FD),
      BubbleKind.vapor => const Color(0xFFFDA4AF),
      BubbleKind.hydrogen => const Color(0xFF6EE7B7),
      BubbleKind.ferro => const Color(0xFFFDBA74),
      BubbleKind.resonant => const Color(0xFFFDE047),
    };

    // Translucent sphere body
    final fillPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: [
          Colors.white.withValues(alpha: 0.42),
          tint.withValues(alpha: 0.24 + bubble.charge * 0.18),
          tint.withValues(alpha: 0.06),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, fillPaint);

    // Rim highlight
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = bubble.charge > 0.2 ? 1.6 : 1.1
        ..color = tint.withValues(alpha: 0.72),
    );

    // Specular glass highlight droplet top-left
    canvas.drawCircle(
      Offset(center.dx - r * 0.34, center.dy - r * 0.34),
      math.max(1.3, r * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.88),
    );
  }

  void _paintEffect(Canvas canvas, Size size, EnergyEffect effect) {
    final p = effect.progress;
    final fade = (1.0 - p).clamp(0.0, 1.0);
    final center = Offset(effect.x * size.width, effect.y * size.height);
    final minDim = math.min(size.width, size.height);

    switch (effect.kind) {
      case EffectKind.shockwave:
      case EffectKind.harmonicRing:
      case EffectKind.fuelBurst:
        final radius = effect.maxRadius * minDim * (0.2 + p * 0.95);
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = (3.2 * fade).clamp(0.8, 3.2)
            ..color = effect.color.withValues(alpha: fade * 0.85),
        );

      case EffectKind.sonoluminescenceFlash:
        final radius = effect.maxRadius * minDim * (0.3 + p * 0.9);
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = RadialGradient(
              colors: [
                Colors.white.withValues(alpha: fade),
                effect.color.withValues(alpha: fade * 0.6),
                effect.color.withValues(alpha: 0.0),
              ],
            ).createShader(Rect.fromCircle(center: center, radius: radius)),
        );
        // Star rays
        final rayPaint = Paint()
          ..color = Colors.white.withValues(alpha: fade * 0.95)
          ..strokeWidth = 1.8;
        for (var i = 0; i < 4; i++) {
          final a = i * (math.pi / 4);
          final len = radius * 1.15;
          canvas.drawLine(
            Offset(
              center.dx - math.cos(a) * len,
              center.dy - math.sin(a) * len,
            ),
            Offset(
              center.dx + math.cos(a) * len,
              center.dy + math.sin(a) * len,
            ),
            rayPaint,
          );
        }

      case EffectKind.electricArc:
        final len = effect.maxRadius * minDim;
        final path = Path()
          ..moveTo(center.dx - len * 0.45, center.dy - len * 0.3)
          ..lineTo(center.dx + len * 0.12, center.dy - len * 0.05)
          ..lineTo(center.dx - len * 0.14, center.dy + len * 0.12)
          ..lineTo(center.dx + len * 0.48, center.dy + len * 0.35);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = effect.color.withValues(alpha: fade),
        );

      case EffectKind.steamMist:
        final radius = effect.maxRadius * minDim * (0.35 + p * 0.7);
        canvas.drawCircle(
          Offset(center.dx, center.dy - p * 18),
          radius,
          Paint()..color = effect.color.withValues(alpha: fade * 0.25),
        );

      case EffectKind.waterRipple:
        final rx = effect.maxRadius * minDim * (0.3 + p);
        canvas.drawOval(
          Rect.fromCenter(center: center, width: rx * 2, height: rx * 0.65),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = effect.color.withValues(alpha: fade * 0.65),
        );

      case EffectKind.floatingText:
        _drawLabel(
          canvas,
          effect.label,
          center,
          effect.color.withValues(alpha: fade),
          12.0,
          bold: true,
        );
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    double fontSize, {
    bool bold = false,
    Color? bgColor,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(center.dx - tp.width / 2, center.dy - tp.height / 2);
    if (bgColor != null) {
      final bgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          offset.dx - 5,
          offset.dy - 2,
          tp.width + 10,
          tp.height + 4,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(bgRect, Paint()..color = bgColor);
    }
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _HydroTankPainter oldDelegate) => true;
}
