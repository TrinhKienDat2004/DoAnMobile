class UserModel {
  final String id;
  final String email;
  final String username;
  final String? avatar;
  final List<String> friends;
  final bool isOnline;

  UserModel({
    required this.id,
    required this.email, 
    required this.username,
    this.avatar,
    this.friends = const [],
    this.isOnline = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      avatar: json['avatar'],
      friends: List<String>.from(json['friends'] ?? []),
      isOnline: json['isOnline'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'avatar': avatar,
      'friends': friends,
      'isOnline': isOnline,
    };
  }
}