/// Clerk Organization in webhook `data`.
class OrganizationPayload {
  const OrganizationPayload({
    required this.id,
    this.name,
    this.slug,
    this.imageUrl,
    this.publicMetadata = const {},
    this.privateMetadata = const {},
    this.maxAllowedMemberships,
    this.createdAt,
    this.updatedAt,
  });

  factory OrganizationPayload.fromJson(Map<String, dynamic> json) {
    return OrganizationPayload(
      id: json['id'] as String,
      name: json['name'] as String?,
      slug: json['slug'] as String?,
      imageUrl: json['image_url'] as String?,
      publicMetadata: _map(json['public_metadata']),
      privateMetadata: _map(json['private_metadata']),
      maxAllowedMemberships: json['max_allowed_memberships'] as int?,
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
  final String? name;
  final String? slug;
  final String? imageUrl;
  final Map<String, dynamic> publicMetadata;
  final Map<String, dynamic> privateMetadata;
  final int? maxAllowedMemberships;
  final int? createdAt;
  final int? updatedAt;
}
