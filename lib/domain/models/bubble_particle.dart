import 'bubble_energy_type.dart';

/// A single simulated gas bubble moving inside the hydro-energy tank.
class BubbleParticle {
  BubbleParticle({
    required this.id,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.kind,
    required this.wobblePhase,
    required this.wobbleFreq,
    this.temperature = 1.0,
    this.charge = 0.0,
    this.fromPlayer = false,
  });

  final int id;

  /// Normalized coordinates inside the tank: x in [0, 1], y in [0, 1] (0 = surface, 1 = floor).
  double x;
  double y;

  /// Normalized velocities per second.
  double vx;
  double vy;

  /// Visual/physical radius in normalized tank width units (approx 0.009..0.030).
  double radius;

  final BubbleKind kind;
  double wobblePhase;
  final double wobbleFreq;

  /// Relative thermal energy (1.0 ambient, >1.5 hot vapor).
  double temperature;

  /// Accumulated triboelectric / acoustic charge for glowing trails.
  double charge;

  /// True when spawned by direct player tap/drag injection (slight bonus).
  final bool fromPlayer;

  /// Tracks which generators this bubble already triggered so each hit feels distinct.
  final Set<BubbleEnergyType> hitGenerators = <BubbleEnergyType>{};

  bool alive = true;
  double age = 0;

  /// Approximate relative volume proportional to r^3 for Archimedes buoyancy scaling.
  double get relativeVolume =>
      (radius / 0.014) * (radius / 0.014) * (radius / 0.014);
}
