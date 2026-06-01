/// Clerk organization membership webhook `data`.
class OrganizationMembershipPayload {
  const OrganizationMembershipPayload({
    required this.id,
    this.organizationId,
    this.userId,
    this.role,
    this.publicMetadata = const {},
    this.privateMetadata = const {},
    this.createdAt,
    this.updatedAt,
  });

  factory OrganizationMembershipPayload.fromJson(Map<String, dynamic> json) {
    return OrganizationMembershipPayload(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String?,
      userId: json['user_id'] as String?,
      role: json['role'] as String?,
      publicMetadata: _map(json['public_metadata']),
      privateMetadata: _map(json['private_metadata']),
      createdAt: json['created_at'] as int?,
      updatedAt: json['updated_at'] as int?,
    );
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  final String id;
  final String? organizationId;
  final String? userId;
  final String? role;
  final Map<String, dynamic> publicMetadata;
  final Map<String, dynamic> privateMetadata;
  final int? createdAt;
  final int? updatedAt;
}
