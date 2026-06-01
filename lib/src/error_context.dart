import 'exceptions.dart';

/// Context passed to [ClerkWebhookErrorCallback].
class ClerkWebhookErrorContext {
  const ClerkWebhookErrorContext({
    this.rawBody,
    this.raw,
    this.rawData,
    this.headers = const {},
    this.clerkEventType,
    this.svixId,
  });

  final String? rawBody;
  final Map<String, dynamic>? raw;
  final Map<String, dynamic>? rawData;
  final Map<String, String> headers;
  final String? clerkEventType;
  final String? svixId;
}

typedef ClerkWebhookErrorCallback = void Function(
  ClerkWebhookException error,
  ClerkWebhookErrorContext context,
);
