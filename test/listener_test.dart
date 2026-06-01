import 'dart:convert';

import 'package:clerk_webhook/clerk_webhook.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

void main() {
  const secret = 'whsec_MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw';
  const msgId = 'msg_listener_test';
  const timestamp = '1614265330';

  ({String body, Map<String, String> headers}) signedUserEvent({
    required String type,
    required Map<String, dynamic> data,
  }) {
    final body = jsonEncode({
      'type': type,
      'object': 'event',
      'data': data,
    });
    final keyBytes = base64.decode('MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw');
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(utf8.encode('$msgId.$timestamp.$body'));
    final sig = 'v1,${base64.encode(digest.bytes)}';
    return (
      body: body,
      headers: {
        'svix-id': msgId,
        'svix-timestamp': timestamp,
        'svix-signature': sig,
      },
    );
  }

  final clock = () => DateTime.fromMillisecondsSinceEpoch(1614265330 * 1000);

  test('dispatches to handler by Clerk type', () async {
    var handled = false;
    final signed = signedUserEvent(
      type: WebhookEvents.user.created,
      data: {
        'id': 'user_1',
        'email_addresses': [
          {
            'email_address': 'u@example.com',
            'primary': true,
          },
        ],
      },
    );

    final listener = WebhookListener(
      config: ClerkWebhookConfig(signingSecret: secret, clock: clock),
      handlers: {
        WebhookEvents.user.created: (event) async {
          handled = true;
          expect(event.data, isA<UserPayload>());
        },
      },
    );

    final result = await listener.handle(
      rawBody: signed.body,
      headers: signed.headers,
    );

    expect(result, isA<ClerkWebhookSuccess>());
    expect(handled, isTrue);
  });

  test('skips events not in allowedEventTypes', () async {
    final signed = signedUserEvent(
      type: WebhookEvents.user.deleted,
      data: {'id': 'user_1', 'deleted': true},
    );

    final listener = WebhookListener(
      config: ClerkWebhookConfig(
        signingSecret: secret,
        clock: clock,
        allowedEventTypes: {WebhookEvents.user.created},
      ),
      handlers: {
        WebhookEvents.user.deleted: (_) async {},
      },
    );

    final result = await listener.handle(
      rawBody: signed.body,
      headers: signed.headers,
    );

    expect(result, isA<ClerkWebhookSkipped>());
  });

  test('builder registers handlers', () async {
    var updated = false;
    final signed = signedUserEvent(
      type: WebhookEvents.user.updated,
      data: {
        'id': 'user_1',
        'email_addresses': [],
      },
    );

    final listener = WebhookListener.builder(
      ClerkWebhookConfig(signingSecret: secret, clock: clock),
    )
      ..on(WebhookEvents.user.updated, (_) async {
        updated = true;
      });

    await listener.build().handle(
          rawBody: signed.body,
          headers: signed.headers,
        );

    expect(updated, isTrue);
  });
}
