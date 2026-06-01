import 'exceptions.dart';
import 'result.dart';

/// Framework-agnostic HTTP response for webhook routes.
class ClerkWebhookHttpResponse {
  const ClerkWebhookHttpResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;

  static ClerkWebhookHttpResponse fromResult(ClerkWebhookResult result) {
    return switch (result) {
      ClerkWebhookSuccess() => const ClerkWebhookHttpResponse(200, 'ok'),
      ClerkWebhookSkipped() => const ClerkWebhookHttpResponse(200, 'skipped'),
      ClerkWebhookFailure(:final error) => fromException(error),
    };
  }

  static ClerkWebhookHttpResponse fromException(ClerkWebhookException error) {
    return switch (error.code) {
      ClerkWebhookErrorCode.missingSigningSecret ||
      ClerkWebhookErrorCode.missingHeaders ||
      ClerkWebhookErrorCode.invalidSignature ||
      ClerkWebhookErrorCode.timestampTooOld ||
      ClerkWebhookErrorCode.timestampTooNew ||
      ClerkWebhookErrorCode.invalidPayload ||
      ClerkWebhookErrorCode.unhandledEvent =>
        ClerkWebhookHttpResponse(400, error.message),
      ClerkWebhookErrorCode.handlerFailed =>
        const ClerkWebhookHttpResponse(500, 'handler error'),
      _ => ClerkWebhookHttpResponse(500, error.message),
    };
  }
}
