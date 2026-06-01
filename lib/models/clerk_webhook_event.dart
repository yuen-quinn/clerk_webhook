import 'clerk_webhook_metadata.dart';

/// Verified Clerk webhook event with raw JSON and optional typed [data].
sealed class ClerkWebhookEvent {
  const ClerkWebhookEvent({
    required this.type,
    required this.object,
    required this.rawBody,
    required this.raw,
    required this.rawData,
    required this.data,
    required this.hasTypedData,
    required this.metadata,
    this.eventAttributes,
  });

  /// Clerk `type`, e.g. `user.created`.
  final String type;

  /// Usually `event`.
  final String object;

  /// Original POST body used for signature verification.
  final String rawBody;

  /// Full decoded webhook JSON envelope.
  final Map<String, dynamic> raw;

  /// `data` node as returned by Clerk (unmodified keys).
  final Map<String, dynamic> rawData;

  /// Strongly typed model when parsing succeeded.
  final Object? data;

  final bool hasTypedData;

  final ClerkWebhookMetadata metadata;

  final Map<String, dynamic>? eventAttributes;
}

/// Known Clerk event with typed [data].
final class ClerkWebhookTypedEvent extends ClerkWebhookEvent {
  const ClerkWebhookTypedEvent({
    required super.type,
    required super.object,
    required super.rawBody,
    required super.raw,
    required super.rawData,
    required super.data,
    required super.metadata,
    super.eventAttributes,
  }) : super(hasTypedData: true);
}

/// Unknown or lenient-parse event; use [rawData] for fields.
final class ClerkWebhookGenericEvent extends ClerkWebhookEvent {
  const ClerkWebhookGenericEvent({
    required super.type,
    required super.object,
    required super.rawBody,
    required super.raw,
    required super.rawData,
    required super.metadata,
    super.eventAttributes,
    super.data,
    super.hasTypedData = false,
  });
}
