class AppConfig {
  const AppConfig._();

  /// Minimum confidence (0.0 - 1.0) required to accept a prediction.
  /// If the model's top class confidence is below this, we treat it as
  /// "no known jersey detected" and block the output.
  static double minConfidenceToAccept = 0.6;

  /// Frame skipping interval for real-time processing
  static int frameSkipInterval = 3;

  /// Smoothing factor for exponential moving average
  static double smoothingFactor = 0.3;

  /// Minimum number of consecutive frames with same prediction
  /// before accepting it (reduces flickering)
  static int minConsistentFrames = 1;
}