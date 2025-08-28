class MealPlan {
  final int? id;
  final String date; // YYYY-MM-DD format
  final String mealType; // e.g., 'Breakfast', 'Lunch', 'Dinner'
  final String description;

  MealPlan({
    this.id,
    required this.date,
    required this.mealType,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'mealType': mealType,
      'description': description,
    };
  }

  factory MealPlan.fromMap(Map<String, dynamic> map) {
    return MealPlan(
      id: map['id'] as int,
      date: map['date'] as String,
      mealType: map['mealType'] as String,
      description: map['description'] as String,
    );
  }

  @override
  String toString() {
    return 'MealPlan{id: $id, date: $date, mealType: $mealType, description: $description}';
  }
}
