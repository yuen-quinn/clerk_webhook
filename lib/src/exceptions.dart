/// Error codes for programmatic handling and HTTP mapping.
enum ClerkWebhookErrorCode {
  missingSigningSecret,
  missingHeaders,
  invalidSignature,
  timestampTooOld,
  timestampTooNew,
  invalidPayload,
  unknownEventType,
  eventNotAllowed,
  unhandledEvent,
  handlerFailed,
}

/// Base exception for all clerk_webhook failures.
sealed class ClerkWebhookException implements Exception {
  const ClerkWebhookException();

  String get message;
  ClerkWebhookErrorCode get code;
}

final class ClerkWebhookVerificationException extends ClerkWebhookException {
  ClerkWebhookVerificationException({
    required this.code,
    required this.message,
    this.missingHeaders = const [],
  });

  @override
  final ClerkWebhookErrorCode code;

  @override
  final String message;

  final List<String> missingHeaders;

  factory ClerkWebhookVerificationException.missingSigningSecret([
    String envName = 'CLERK_WEBHOOK_SIGNING_SECRET',
  ]) =>
      ClerkWebhookVerificationException(
        code: ClerkWebhookErrorCode.missingSigningSecret,
        message:
            'Missing webhook signing secret. Set $envName or pass signingSecret.',
      );

  factory ClerkWebhookVerificationException.missingHeaders(
    List<String> headers,
  ) =>
      ClerkWebhookVerificationException(
        code: ClerkWebhookErrorCode.missingHeaders,
        message: 'Missing required webhook headers: ${headers.join(', ')}',
        missingHeaders: headers,
      );

  factory ClerkWebhookVerificationException.invalidSignature([
    String detail = 'Invalid signature',
  ]) =>
      ClerkWebhookVerificationException(
        code: ClerkWebhookErrorCode.invalidSignature,
        message: detail,
      );

  factory ClerkWebhookVerificationException.timestampTooOld() =>
      ClerkWebhookVerificationException(
        code: ClerkWebhookErrorCode.timestampTooOld,
        message: 'Webhook timestamp is too old',
      );

  factory ClerkWebhookVerificationException.timestampTooNew() =>
      ClerkWebhookVerificationException(
        code: ClerkWebhookErrorCode.timestampTooNew,
        message: 'Webhook timestamp is too new',
      );
}

final class ClerkWebhookParseException extends ClerkWebhookException {
  ClerkWebhookParseException({
    required this.message,
    this.clerkEventType,
    this.cause,
  });

  @override
  final ClerkWebhookErrorCode code = ClerkWebhookErrorCode.invalidPayload;

  @override
  final String message;

  final String? clerkEventType;
  final Object? cause;
}

final class ClerkWebhookUnhandledEventException extends ClerkWebhookException {
  ClerkWebhookUnhandledEventException(this.clerkEventType);

  final String clerkEventType;

  @override
  final ClerkWebhookErrorCode code = ClerkWebhookErrorCode.unhandledEvent;

  @override
  String get message =>
      'No handler registered for Clerk event type: $clerkEventType';
}

final class ClerkWebhookHandlerException extends ClerkWebhookException {
  ClerkWebhookHandlerException({
    required this.clerkEventType,
    required this.error,
    required this.stackTrace,
  });

  final String clerkEventType;
  final Object error;
  final StackTrace stackTrace;

  @override
  final ClerkWebhookErrorCode code = ClerkWebhookErrorCode.handlerFailed;

  @override
  String get message =>
      'Handler failed for $clerkEventType: $error';
}
