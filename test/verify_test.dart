import 'dart:convert';

import 'package:clerk_webhook/clerk_webhook.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

void main() {
  // Svix docs example secret (test only).
  const secret = 'whsec_MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw';
  const msgId = 'msg_p5jXN8AQM9LWM0D4loKWxJek';
  const timestamp = '1614265330';
  const body = '{"test": 2432232314}';

  late String signature;

  setUpAll(() {
    final keyBytes = base64.decode('MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw');
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(utf8.encode('$msgId.$timestamp.$body'));
    signature = 'v1,${base64.encode(digest.bytes)}';
  });

  ClerkWebhookConfig testConfig(DateTime now) => ClerkWebhookConfig(
        signingSecret: secret,
        clock: () => now,
      );

  Map<String, String> headers() => {
        'svix-id': msgId,
        'svix-timestamp': timestamp,
        'svix-signature': signature,
      };

  group('ClerkWebhookVerifier', () {
    test('verifies valid Svix signature', () {
      final config = testConfig(
        DateTime.fromMillisecondsSinceEpoch(1614265330 * 1000),
      );
      // Generic JSON — not a full Clerk envelope; parser needs type for events
      expect(
        () => ClerkWebhookVerifier(config).verify(
          rawBody: body,
          headers: headers(),
        ),
        throwsA(isA<ClerkWebhookParseException>()),
      );
    });

    test('verifies and parses user.created', () {
      final now = DateTime.fromMillisecondsSinceEpoch(1614265330 * 1000);
      final userBody = jsonEncode({
        'type': WebhookEvents.user.created,
        'object': 'event',
        'data': {
          'id': 'user_123',
          'email_addresses': [
            {
              'id': 'idn_1',
              'email_address': 'a@example.com',
              'primary': true,
            },
          ],
          'first_name': 'Ada',
          'last_name': 'Lovelace',
        },
      });

      final keyBytes = base64.decode('MfKQ9r8GKYqrTwjUPD8ILPZIo2LaLaSw');
      final hmac = Hmac(sha256, keyBytes);
      final digest = hmac.convert(
        utf8.encode('$msgId.$timestamp.$userBody'),
      );
      final sig = 'v1,${base64.encode(digest.bytes)}';

      final event = ClerkWebhookVerifier(testConfig(now)).verify(
        rawBody: userBody,
        headers: {
          'svix-id': msgId,
          'svix-timestamp': timestamp,
          'svix-signature': sig,
        },
      );

      expect(event.type, WebhookEvents.user.created);
      expect(event.rawData['id'], 'user_123');
      expect(event.hasTypedData, isTrue);
      final user = event.data! as UserPayload;
      expect(user.primaryEmail, 'a@example.com');
      expect(user.firstName, 'Ada');
    });

    test('rejects invalid signature', () {
      final config = testConfig(
        DateTime.fromMillisecondsSinceEpoch(1614265330 * 1000),
      );
      expect(
        () => ClerkWebhookVerifier(config).verify(
          rawBody: body,
          headers: {
            ...headers(),
            'svix-signature': 'v1,invalid',
          },
        ),
        throwsA(
          isA<ClerkWebhookVerificationException>().having(
            (e) => e.code,
            'code',
            ClerkWebhookErrorCode.invalidSignature,
          ),
        ),
      );
    });

    test('rejects expired timestamp', () {
      final config = testConfig(
        DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000),
      );
      expect(
        () => ClerkWebhookVerifier(config).verify(
          rawBody: body,
          headers: headers(),
        ),
        throwsA(
          isA<ClerkWebhookVerificationException>().having(
            (e) => e.code,
            'code',
            ClerkWebhookErrorCode.timestampTooOld,
          ),
        ),
      );
    });
  });

  group('ClerkWebhookHttpResponse', () {
    test('maps verification failure to 400', () {
      final response = ClerkWebhookHttpResponse.fromException(
        ClerkWebhookVerificationException.invalidSignature(),
      );
      expect(response.statusCode, 400);
    });

    test('maps handler failure to 500', () {
      final response = ClerkWebhookHttpResponse.fromException(
        ClerkWebhookHandlerException(
          clerkEventType: WebhookEvents.user.created,
          error: StateError('db'),
          stackTrace: StackTrace.empty,
        ),
      );
      expect(response.statusCode, 500);
    });
  });
}
