class User1 {
  final String uid;
  final String name;
  final String email;
  final String? avatar; 

  User1({
    required this.uid,
    required this.name,
    required this.email,
    this.avatar,
  });

  // Factory method to create a User1 from Firestore document
  factory User1.fromMap(Map<String, dynamic> data, String uid) {
    return User1(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      avatar: data['avatar'],
    );
  }

  // Convert to map to store in Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'avatar': avatar,
    };
  }
}
