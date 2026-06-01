import 'package:clerk_webhook/clerk_webhook.dart';

/// Example: configure listener and handle results (no HTTP server).
void main() {
  final config = ClerkWebhookConfig(
    signingSecret: const String.fromEnvironment(
      'CLERK_WEBHOOK_SIGNING_SECRET',
    ),
    allowedEventTypes: {
      WebhookEvents.user.created,
      WebhookEvents.user.updated,
      WebhookEvents.user.deleted,
    },
  );

  // ignore: unused_local_variable
  final listener = _buildListener(config);

  // ignore: avoid_print
  print('Set CLERK_WEBHOOK_SIGNING_SECRET, POST raw body to your route, then:');
  // ignore: avoid_print
  print('  final result = await listener.handle(rawBody: raw, headers: headers);');
  // ignore: avoid_print
  print('  final http = ClerkWebhookHttpResponse.fromResult(result);');
}

WebhookListener _buildListener(ClerkWebhookConfig config) {
  return WebhookListener(
    config: config,
    onError: (error, ctx) {
      // ignore: avoid_print
      print('Webhook error [${error.code}]: ${error.message}');
      if (ctx.svixId != null) {
        // ignore: avoid_print
        print('  svix-id: ${ctx.svixId}');
      }
    },
    handlers: {
      WebhookEvents.user.created: (event) async {
        final user = event.data! as UserPayload;
        // ignore: avoid_print
        print('Create user ${user.id} (${user.primaryEmail})');
      },
      WebhookEvents.user.updated: (event) async {
        final user = event.data! as UserPayload;
        // ignore: avoid_print
        print('Update user ${user.id}');
      },
      WebhookEvents.user.deleted: (event) async {
        final deleted = event.data! as DeletedObjectPayload;
        // ignore: avoid_print
        print('Delete user ${deleted.id}');
      },
    },
  );
}
