/// Clerk 官方 webhook 事件名（与 Dashboard 一致）。
///
/// 用法：`WebhookEvents.user.created` → `'user.created'`
abstract final class WebhookEvents {
  static const user = UserEvents._();
  static const session = SessionEvents._();
  static const organization = OrganizationEvents._();
  static const organizationMembership = OrganizationMembershipEvents._();
  static const organizationInvitation = OrganizationInvitationEvents._();

  static final allKnown = <String>[
    user.created,
    user.updated,
    user.deleted,
    session.created,
    session.ended,
    session.removed,
    session.revoked,
    organization.created,
    organization.updated,
    organization.deleted,
    organizationMembership.created,
    organizationMembership.updated,
    organizationMembership.deleted,
    organizationInvitation.created,
    organizationInvitation.revoked,
    organizationInvitation.accepted,
  ];
}

/// `user.*` 事件
final class UserEvents {
  const UserEvents._();

  String get created => 'user.created';
  String get updated => 'user.updated';
  String get deleted => 'user.deleted';
}

/// `session.*` 事件
final class SessionEvents {
  const SessionEvents._();

  String get created => 'session.created';
  String get ended => 'session.ended';
  String get removed => 'session.removed';
  String get revoked => 'session.revoked';
}

/// `organization.*` 事件
final class OrganizationEvents {
  const OrganizationEvents._();

  String get created => 'organization.created';
  String get updated => 'organization.updated';
  String get deleted => 'organization.deleted';
}

/// `organizationMembership.*` 事件
final class OrganizationMembershipEvents {
  const OrganizationMembershipEvents._();

  String get created => 'organizationMembership.created';
  String get updated => 'organizationMembership.updated';
  String get deleted => 'organizationMembership.deleted';
}

/// `organizationInvitation.*` 事件
final class OrganizationInvitationEvents {
  const OrganizationInvitationEvents._();

  String get created => 'organizationInvitation.created';
  String get revoked => 'organizationInvitation.revoked';
  String get accepted => 'organizationInvitation.accepted';
}

/// [WebhookEvents] 的枚举视图。
enum WebhookEventType {
  userCreated('user.created'),
  userUpdated('user.updated'),
  userDeleted('user.deleted'),
  sessionCreated('session.created'),
  sessionEnded('session.ended'),
  sessionRemoved('session.removed'),
  sessionRevoked('session.revoked'),
  organizationCreated('organization.created'),
  organizationUpdated('organization.updated'),
  organizationDeleted('organization.deleted'),
  organizationMembershipCreated('organizationMembership.created'),
  organizationMembershipUpdated('organizationMembership.updated'),
  organizationMembershipDeleted('organizationMembership.deleted'),
  organizationInvitationCreated('organizationInvitation.created'),
  organizationInvitationRevoked('organizationInvitation.revoked'),
  organizationInvitationAccepted('organizationInvitation.accepted');

  const WebhookEventType(this.clerkType);

  final String clerkType;

  static WebhookEventType? tryParse(String clerkType) {
    for (final value in WebhookEventType.values) {
      if (value.clerkType == clerkType) return value;
    }
    return null;
  }
}
