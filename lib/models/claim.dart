class Claim {
  int? id;
  int userId;
  String type;
  double amount;
  String date;
  String status;
  String description;
  String createdAt;
  String? imagePath;

  Claim({
    this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.date,
    required this.status,
    required this.description,
    required this.createdAt,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'date': date,
      'status': status,
      'description': description,
      'created_at': createdAt,
      'image_path': imagePath,
    };
  }

  factory Claim.fromMap(Map<String, dynamic> map) {
    return Claim(
      id: map['id'],
      userId: map['user_id'],
      type: map['type'],
      amount: map['amount'],
      date: map['date'],
      status: map['status'],
      description: map['description'],
      createdAt: map['created_at'],
      imagePath: map['image_path'],
    );
  }
}
