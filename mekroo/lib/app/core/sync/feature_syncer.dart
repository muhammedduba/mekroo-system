abstract class FeatureSyncer {
  String get featureKey;
  Future<void> sync();
}
