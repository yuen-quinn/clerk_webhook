/// Clerk deleted object payload (`user.deleted`, `organization.deleted`, etc.).
class DeletedObjectPayload {
  const DeletedObjectPayload({
    required this.id,
    this.deleted = true,
    this.object,
  });

  factory DeletedObjectPayload.fromJson(Map<String, dynamic> json) {
    return DeletedObjectPayload(
      id: json['id'] as String,
      deleted: json['deleted'] as bool? ?? true,
      object: json['object'] as String?,
    );
  }

  final String id;
  final bool deleted;
  final String? object;

  Map<String, dynamic> toJson() => {
        'id': id,
        'deleted': deleted,
        if (object != null) 'object': object,
      };
}
