class HealthData {
  final double heartRate;
  final double spo2;
  final int steps;
  final DateTime timestamp;

  HealthData({
    required this.heartRate,
    required this.spo2,
    required this.steps,
    required this.timestamp,
  });

  HealthData copyWith({
    double? heartRate,
    double? spo2,
    int? steps,
    DateTime? timestamp,
  }) {
    return HealthData(
      heartRate: heartRate ?? this.heartRate,
      spo2: spo2 ?? this.spo2,
      steps: steps ?? this.steps,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
