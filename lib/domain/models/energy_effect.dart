import 'package:material_ui/material_ui.dart';

enum EffectKind {
  shockwave,
  sonoluminescenceFlash,
  electricArc,
  steamMist,
  fuelBurst,
  harmonicRing,
  waterRipple,
  floatingText,
}

/// Ephemeral visual feedback particle rendered in the tank canvas.
class EnergyEffect {
  EnergyEffect({
    required this.kind,
    required this.x,
    required this.y,
    required this.color,
    required this.maxLifetime,
    this.maxRadius = 0.08,
    this.label = '',
    this.angle = 0,
  });

  final EffectKind kind;
  double x;
  double y;
  final Color color;
  final double maxLifetime;
  final double maxRadius;
  final String label;
  final double angle;

  double elapsed = 0;

  double get progress => (elapsed / maxLifetime).clamp(0.0, 1.0);
  bool get isExpired => elapsed >= maxLifetime;
}
