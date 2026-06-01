import '../models/clerk_webhook_event.dart';
import 'exceptions.dart';

/// Whether [WebhookListener.handle] returns a result or throws.
enum ClerkWebhookErrorMode {
  result,
  throwOnError,
}

/// Outcome of processing a webhook request.
sealed class ClerkWebhookResult {
  const ClerkWebhookResult();
}

final class ClerkWebhookSuccess extends ClerkWebhookResult {
  const ClerkWebhookSuccess({
    required this.event,
    this.svixId,
    this.handlerInvoked = true,
  });

  final ClerkWebhookEvent event;
  final String? svixId;
  final bool handlerInvoked;
}

final class ClerkWebhookSkipped extends ClerkWebhookResult {
  const ClerkWebhookSkipped({
    required this.clerkEventType,
    this.event,
    this.svixId,
  });

  final String clerkEventType;
  final ClerkWebhookEvent? event;
  final String? svixId;
}

final class ClerkWebhookFailure extends ClerkWebhookResult {
  const ClerkWebhookFailure(this.error);

  final ClerkWebhookException error;
}
