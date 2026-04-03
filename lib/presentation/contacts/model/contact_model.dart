class ContactModel {
  final String name;
  final String phoneNumber;
  final String? imageUrl;
  final String? initials;
  final bool isRegistered; // ✅ true = app user, false = not joined

  ContactModel({
    required this.name,
    required this.phoneNumber,
    this.imageUrl,
    this.initials,
    this.isRegistered = false,
  });

  // ✅ Convert JSON → ContactModel (for cache restore)
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      imageUrl: json['imageUrl'],
      initials: json['initials'],
      isRegistered: json['isRegistered'] ?? false,
    );
  }

  // ✅ Convert ContactModel → JSON (for cache save)
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'imageUrl': imageUrl,
      'initials': initials,
      'isRegistered': isRegistered,
    };
  }
}
