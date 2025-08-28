class Contribution {
  final int? id;
  final String date; // YYYY-MM-DD format
  final int memberId; // Foreign key to Member
  final double amount;

  Contribution({
    this.id,
    required this.date,
    required this.memberId,
    required this.amount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'memberId': memberId,
      'amount': amount,
    };
  }

  factory Contribution.fromMap(Map<String, dynamic> map) {
    return Contribution(
      id: map['id'] as int,
      date: map['date'] as String,
      memberId: map['memberId'] as int,
      amount: map['amount'] as double,
    );
  }

  @override
  String toString() {
    return 'Contribution{id: $id, date: $date, memberId: $memberId, amount: $amount}';
  }
}
