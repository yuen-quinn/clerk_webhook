/// Clerk Session in webhook `data` for session.* events.
class SessionPayload {
  const SessionPayload({
    required this.id,
    this.userId,
    this.status,
    this.lastActiveAt,
    this.expireAt,
    this.abandonAt,
    this.clientId,
  });

  factory SessionPayload.fromJson(Map<String, dynamic> json) {
    return SessionPayload(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      status: json['status'] as String?,
      lastActiveAt: json['last_active_at'] as int?,
      expireAt: json['expire_at'] as int?,
      abandonAt: json['abandon_at'] as int?,
      clientId: json['client_id'] as String?,
    );
  }

  final String id;
  final String? userId;
  final String? status;
  final int? lastActiveAt;
  final int? expireAt;
  final int? abandonAt;
  final String? clientId;
}
