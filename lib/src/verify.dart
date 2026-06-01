import '../models/clerk_webhook_event.dart';
import '../models/clerk_webhook_metadata.dart';
import 'config.dart';
import 'event_parser.dart';
import 'standard_webhooks.dart';

/// Verifies and parses Clerk webhook requests.
class ClerkWebhookVerifier {
  ClerkWebhookVerifier(this.config);

  final ClerkWebhookConfig config;

  late final StandardWebhookVerifier _standard = _buildVerifier();

  StandardWebhookVerifier _buildVerifier() {
    final secret = resolveSigningSecret(config);
    final keyBytes = StandardWebhookVerifier.decodeSecret(
      secret,
      config.secretFormat,
    );
    return StandardWebhookVerifier(
      secretKeyBytes: keyBytes,
      timestampTolerance: config.timestampTolerance,
      verifyTimestamp: config.verifyTimestamp,
      clock: config.clock,
    );
  }

  /// Verifies signature and returns a [ClerkWebhookEvent] with raw + typed data.
  ClerkWebhookEvent verify({
    required String rawBody,
    required Map<String, String> headers,
  }) {
    final standardHeaders = StandardWebhookVerifier.normalizeHeaders(
      headers,
      headerMode: config.headerMode,
    );

    final raw = _standard.verify(rawBody, standardHeaders);
    final metadata = ClerkWebhookMetadata(
      svixId: standardHeaders['webhook-id'] ?? '',
      svixTimestamp: standardHeaders['webhook-timestamp'] ?? '',
      headers: Map.unmodifiable(standardHeaders),
    );

    return ClerkWebhookEventParser(config: config).parse(
      rawBody: rawBody,
      raw: raw,
      metadata: metadata,
    );
  }
}

/// Convenience function matching Clerk SDK naming.
ClerkWebhookEvent verifyWebhook({
  required String rawBody,
  required Map<String, String> headers,
  ClerkWebhookConfig config = const ClerkWebhookConfig(),
}) {
  return ClerkWebhookVerifier(config).verify(
    rawBody: rawBody,
    headers: headers,
  );
}
