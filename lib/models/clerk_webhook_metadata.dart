/// Delivery metadata from Svix / Standard Webhooks headers.
class ClerkWebhookMetadata {
  const ClerkWebhookMetadata({
    required this.svixId,
    required this.svixTimestamp,
    required this.headers,
  });

  final String svixId;
  final String svixTimestamp;
  final Map<String, String> headers;
}
