class BPSugarReading {
  String? id;
  double systolic; // BP systolic
  double diastolic; // BP diastolic
  double sugarLevel; // Blood sugar level
  DateTime timestamp;
  String notes;

  BPSugarReading({
    this.id,
    required this.systolic,
    required this.diastolic,
    required this.sugarLevel,
    required this.timestamp,
    this.notes = '',
  });

  // Convert to map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'systolic': systolic,
      'diastolic': diastolic,
      'sugarLevel': sugarLevel,
      'timestamp': timestamp,
      'notes': notes,
    };
  }

  // Create from map/Firebase data
  factory BPSugarReading.fromMap(Map<String, dynamic> data, String id) {
    return BPSugarReading(
      id: id,
      systolic: (data['systolic'] ?? 0).toDouble(),
      diastolic: (data['diastolic'] ?? 0).toDouble(),
      sugarLevel: (data['sugarLevel'] ?? 0).toDouble(),
      timestamp: (data['timestamp'] as dynamic).toDate() ?? DateTime.now(),
      notes: data['notes'] ?? '',
    );
  }

  // Get formatted date string
  String getFormattedDate() {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }

  // Get formatted time string
  String getFormattedTime() {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  // Status indicators
  String getBPStatus() {
    if (systolic < 120 && diastolic < 80) return 'Normal';
    if (systolic < 130 && diastolic < 80) return 'Elevated';
    if (systolic < 140 || diastolic < 90) return 'High BP Stage 1';
    return 'High BP Stage 2';
  }

  String getSugarStatus() {
    if (sugarLevel < 100) return 'Normal';
    if (sugarLevel < 125) return 'Prediabetic';
    return 'Diabetic';
  }
}
