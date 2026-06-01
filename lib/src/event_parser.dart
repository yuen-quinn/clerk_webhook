import '../models/clerk_webhook_event.dart';
import '../models/clerk_webhook_metadata.dart';
import '../models/payloads/deleted_object_payload.dart';
import '../models/payloads/organization_invitation_payload.dart';
import '../models/payloads/organization_membership_payload.dart';
import '../models/payloads/organization_payload.dart';
import '../models/payloads/session_payload.dart';
import '../models/payloads/user_payload.dart';
import 'webhook_events.dart';
import 'config.dart';
import 'exceptions.dart';

/// Builds [ClerkWebhookEvent] from verified JSON envelope.
class ClerkWebhookEventParser {
  const ClerkWebhookEventParser({required this.config});

  final ClerkWebhookConfig config;

  ClerkWebhookEvent parse({
    required String rawBody,
    required Map<String, dynamic> raw,
    required ClerkWebhookMetadata metadata,
  }) {
    final type = raw['type'];
    if (type is! String || type.isEmpty) {
      throw ClerkWebhookParseException(
        message: 'Missing or invalid webhook type field',
      );
    }

    final object = raw['object'] as String? ?? 'event';
    final rawData = _dataMap(raw['data']);
    final eventAttributes = _optionalMap(raw['event_attributes']);
    final body = config.retainRawBody ? rawBody : '';

    Object? typed;
    var hasTyped = false;

    try {
      typed = _parseTypedData(type, rawData);
      hasTyped = typed != null;
    } catch (e) {
      if (config.parseMode == ClerkWebhookParseMode.strict) {
        throw ClerkWebhookParseException(
          message: 'Failed to parse typed data for $type: $e',
          clerkEventType: type,
          cause: e,
        );
      }
    }

    if (hasTyped && typed != null) {
      return ClerkWebhookTypedEvent(
        type: type,
        object: object,
        rawBody: body,
        raw: raw,
        rawData: rawData,
        data: typed,
        metadata: metadata,
        eventAttributes: eventAttributes,
      );
    }

    return ClerkWebhookGenericEvent(
      type: type,
      object: object,
      rawBody: body,
      raw: raw,
      rawData: rawData,
      data: typed ?? rawData,
      hasTypedData: hasTyped,
      metadata: metadata,
      eventAttributes: eventAttributes,
    );
  }

  static Map<String, dynamic> _dataMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  static Map<String, dynamic>? _optionalMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  static Object? _parseTypedData(String type, Map<String, dynamic> rawData) {
    final e = WebhookEvents.user;
    final s = WebhookEvents.session;
    final o = WebhookEvents.organization;
    final m = WebhookEvents.organizationMembership;
    final i = WebhookEvents.organizationInvitation;

    if (type == e.created || type == e.updated) {
      return UserPayload.fromJson(rawData);
    }
    if (type == e.deleted) {
      return DeletedObjectPayload.fromJson(rawData);
    }
    if (type == s.created ||
        type == s.ended ||
        type == s.removed ||
        type == s.revoked) {
      return SessionPayload.fromJson(rawData);
    }
    if (type == o.created || type == o.updated) {
      return OrganizationPayload.fromJson(rawData);
    }
    if (type == o.deleted) {
      return DeletedObjectPayload.fromJson(rawData);
    }
    if (type == m.created || type == m.updated || type == m.deleted) {
      return OrganizationMembershipPayload.fromJson(rawData);
    }
    if (type == i.created || type == i.revoked) {
      return OrganizationInvitationPayload.fromJson(rawData);
    }
    if (type == i.accepted) {
      return OrganizationInvitationAcceptedPayload.fromJson(rawData);
    }
    return null;
  }
}
