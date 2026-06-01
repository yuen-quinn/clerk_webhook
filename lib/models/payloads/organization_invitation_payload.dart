/// Clerk organization invitation webhook `data`.
class OrganizationInvitationPayload {
  const OrganizationInvitationPayload({
    required this.id,
    this.emailAddress,
    this.organizationId,
    this.role,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory OrganizationInvitationPayload.fromJson(Map<String, dynamic> json) {
    return OrganizationInvitationPayload(
      id: json['id'] as String,
      emailAddress: json['email_address'] as String?,
      organizationId: json['organization_id'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as int?,
      updatedAt: json['updated_at'] as int?,
    );
  }

  final String id;
  final String? emailAddress;
  final String? organizationId;
  final String? role;
  final String? status;
  final int? createdAt;
  final int? updatedAt;
}

/// `organizationInvitation.accepted` may include extra fields.
class OrganizationInvitationAcceptedPayload
    extends OrganizationInvitationPayload {
  const OrganizationInvitationAcceptedPayload({
    required super.id,
    super.emailAddress,
    super.organizationId,
    super.role,
    super.status,
    super.createdAt,
    super.updatedAt,
    this.userId,
  });

  factory OrganizationInvitationAcceptedPayload.fromJson(
    Map<String, dynamic> json,
  ) {
    return OrganizationInvitationAcceptedPayload(
      id: json['id'] as String,
      emailAddress: json['email_address'] as String?,
      organizationId: json['organization_id'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      createdAt: json['created_at'] as int?,
      updatedAt: json['updated_at'] as int?,
      userId: json['user_id'] as String?,
    );
  }

  final String? userId;
}
