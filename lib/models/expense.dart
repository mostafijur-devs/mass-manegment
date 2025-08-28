class Expense {
  final int? id;
  final String date; // YYYY-MM-DD format
  final String description;
  final double amount;
  final String category; // e.g., 'Groceries', 'Utilities', 'Rent'
  final int paidByMemberId; // Foreign key to Member

  Expense({
    this.id,
    required this.date,
    required this.description,
    required this.amount,
    required this.category,
    required this.paidByMemberId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'description': description,
      'amount': amount,
      'category': category,
      'paidByMemberId': paidByMemberId,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int,
      date: map['date'] as String,
      description: map['description'] as String,
      amount: map['amount'] as double,
      category: map['category'] as String,
      paidByMemberId: map['paidByMemberId'] as int,
    );
  }

  @override
  String toString() {
    return 'Expense{id: $id, date: $date, description: $description, amount: $amount, category: $category, paidByMemberId: $paidByMemberId}';
  }
}
