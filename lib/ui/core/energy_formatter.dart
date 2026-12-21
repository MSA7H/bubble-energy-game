/// Formats energy (Joules) and power (Watts) into crisp scientific units.
class EnergyFormatter {
  EnergyFormatter._();

  static String formatJoules(double joules) {
    return _format(joules, const ['J', 'kJ', 'MJ', 'GJ', 'TJ']);
  }

  static String formatWatts(double watts) {
    return _format(watts, const ['W', 'kW', 'MW', 'GW', 'TW']);
  }

  static String formatCompact(double value) {
    return _format(value, const ['', 'K', 'M', 'B', 'T']);
  }

  static String _format(double value, List<String> units) {
    if (value.isNaN || value.isInfinite) return '0 ${units.first}'.trim();
    final negative = value < 0;
    var scaled = value.abs();
    var idx = 0;

    while (scaled >= 1000 && idx < units.length - 1) {
      scaled /= 1000;
      idx++;
    }

    final formatted = idx == 0
        ? (scaled >= 100
              ? scaled.toStringAsFixed(0)
              : scaled >= 10
              ? scaled.toStringAsFixed(1)
              : scaled.toStringAsFixed(
                  scaled == scaled.roundToDouble() ? 0 : 1,
                ))
        : (scaled >= 100
              ? scaled.toStringAsFixed(1)
              : scaled.toStringAsFixed(2));

    final sign = negative ? '-' : '';
    final suffix = units[idx].isEmpty ? '' : ' ${units[idx]}';
    return '$sign$formatted$suffix';
  }
}
