class FoodInventory {
  final int? id;
  final double totalQuantity;
  final double remainingQuantity;
  final DateTime lastUpdated;

  FoodInventory({
    this.id,
    required this.totalQuantity,
    required this.remainingQuantity,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'totalQuantity': totalQuantity,
      'remainingQuantity': remainingQuantity,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory FoodInventory.fromMap(Map<String, dynamic> map) {
    return FoodInventory(
      id: map['id'] as int?,
      totalQuantity: map['totalQuantity'] as double,
      remainingQuantity: map['remainingQuantity'] as double,
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
    );
  }

  double get percentageRemaining {
    if (totalQuantity == 0) return 0;
    return (remainingQuantity / totalQuantity) * 100;
  }
}

