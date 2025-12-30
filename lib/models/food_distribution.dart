class FoodDistribution {
  final int? id;
  final DateTime date;
  final double quantity;
  final String type; // 'manual' ou 'scheduled'

  FoodDistribution({
    this.id,
    required this.date,
    required this.quantity,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'quantity': quantity,
      'type': type,
    };
  }

  factory FoodDistribution.fromMap(Map<String, dynamic> map) {
    return FoodDistribution(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      quantity: map['quantity'] as double,
      type: map['type'] as String,
    );
  }
}

