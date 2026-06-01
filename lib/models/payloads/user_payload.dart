/// Clerk User object in webhook `data` for `user.created` / `user.updated`.
class UserPayload {
  const UserPayload({
    required this.id,
    this.emailAddresses = const [],
    this.firstName,
    this.lastName,
    this.imageUrl,
    this.username,
    this.publicMetadata = const {},
    this.privateMetadata = const {},
    this.unsafeMetadata = const {},
  });

  factory UserPayload.fromJson(Map<String, dynamic> json) {
    final emails = json['email_addresses'];
    return UserPayload(
      id: json['id'] as String,
      emailAddresses: emails is List
          ? emails
              .whereType<Map<String, dynamic>>()
              .map(EmailAddress.fromJson)
              .toList()
          : const [],
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      imageUrl: json['image_url'] as String?,
      username: json['username'] as String?,
      publicMetadata:
          _metadataMap(json['public_metadata']),
      privateMetadata:
          _metadataMap(json['private_metadata']),
      unsafeMetadata:
          _metadataMap(json['unsafe_metadata']),
    );
  }

  static Map<String, dynamic> _metadataMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  final String id;
  final List<EmailAddress> emailAddresses;
  final String? firstName;
  final String? lastName;
  final String? imageUrl;
  final String? username;
  final Map<String, dynamic> publicMetadata;
  final Map<String, dynamic> privateMetadata;
  final Map<String, dynamic> unsafeMetadata;

  String? get primaryEmail {
    final primary = emailAddresses.where((e) => e.primary).toList();
    if (primary.isNotEmpty) return primary.first.emailAddress;
    if (emailAddresses.isNotEmpty) {
      return emailAddresses.first.emailAddress;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email_addresses':
            emailAddresses.map((e) => e.toJson()).toList(),
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (imageUrl != null) 'image_url': imageUrl,
        if (username != null) 'username': username,
        'public_metadata': publicMetadata,
        'private_metadata': privateMetadata,
        'unsafe_metadata': unsafeMetadata,
      };
}

class EmailAddress {
  const EmailAddress({
    required this.id,
    required this.emailAddress,
    this.primary = false,
  });

  factory EmailAddress.fromJson(Map<String, dynamic> json) {
    return EmailAddress(
      id: json['id'] as String? ?? '',
      emailAddress: json['email_address'] as String,
      primary: json['primary'] as bool? ?? false,
    );
  }

  final String id;
  final String emailAddress;
  final bool primary;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email_address': emailAddress,
        'primary': primary,
      };
}
