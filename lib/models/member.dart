class Member {
  final int? id; // Nullable for when a new member is created (ID assigned by DB)
  final String name;
  final String contact;

  Member({this.id, required this.name, required this.contact});

  // Convert a Member object into a Map. The keys must correspond to the names of the
  // columns in the database.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
    };
  }

  // Extract a Member object from a Map.
  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] as int,
      name: map['name'] as String,
      contact: map['contact'] as String,
    );
  }

  // Override toString to make it easier to see information about
  // each member when using the print statement.
  @override
  String toString() {
    return 'Member{id: $id, name: $name, contact: $contact}';
  }
}
