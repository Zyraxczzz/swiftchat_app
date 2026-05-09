class AppUser {
  final String uid;
  final String name;
  final String email;
  final String avatarUrl;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.avatarUrl,
  });

  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] as String,
      name: data['name'] as String,
      email: data['email'] as String,
      avatarUrl: data['avatarUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'uid': uid, 'name': name, 'email': email, 'avatarUrl': avatarUrl};
  }
}
