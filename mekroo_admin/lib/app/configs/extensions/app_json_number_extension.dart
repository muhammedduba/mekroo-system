/// Writes numbers like `JSON.stringify`: `20` (not `20.0`), `0.5`, and `0` for `-0`.
extension AppJsonNumberExtension on double {
  Object toJsonNumber() {
    if (isFinite && this == truncateToDouble() && abs() < 1e21) return toInt();
    return this;
  }
}
