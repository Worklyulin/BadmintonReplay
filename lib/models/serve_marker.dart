class ServeMarker {
  final String id;
  final double timestamp;
  final double confidence;
  final bool isManual;

  const ServeMarker({
    required this.id,
    required this.timestamp,
    required this.confidence,
    this.isManual = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'timestamp': timestamp,
        'confidence': confidence,
        'is_manual': isManual ? 1 : 0,
      };

  factory ServeMarker.fromMap(Map<String, dynamic> map) => ServeMarker(
        id: map['id'] as String,
        timestamp: (map['timestamp'] as num).toDouble(),
        confidence: (map['confidence'] as num).toDouble(),
        isManual: (map['is_manual'] as int) == 1,
      );
}
