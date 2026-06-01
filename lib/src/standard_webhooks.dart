import 'dart:convert';
import 'dart:io' show Platform;

import 'package:crypto/crypto.dart';

import 'config.dart';
import 'exceptions.dart';

const _webhookIdHeader = 'webhook-id';
const _webhookTimestampHeader = 'webhook-timestamp';
const _webhookSignatureHeader = 'webhook-signature';

const _svixIdHeader = 'svix-id';
const _svixTimestampHeader = 'svix-timestamp';
const _svixSignatureHeader = 'svix-signature';

/// Standard Webhooks signature verification (used by Clerk via Svix).
class StandardWebhookVerifier {
  StandardWebhookVerifier({
    required List<int> secretKeyBytes,
    required Duration timestampTolerance,
    required bool verifyTimestamp,
    DateTime Function()? clock,
  })  : _secretKeyBytes = secretKeyBytes,
        _timestampTolerance = timestampTolerance,
        _verifyTimestamp = verifyTimestamp,
        _clock = clock ?? DateTime.now;

  final List<int> _secretKeyBytes;
  final Duration _timestampTolerance;
  final bool _verifyTimestamp;
  final DateTime Function() _clock;

  static List<int> decodeSecret(
    String secret,
    ClerkWebhookSecretFormat format,
  ) {
    if (secret.isEmpty) {
      throw ArgumentError('Signing secret cannot be empty');
    }
    switch (format) {
      case ClerkWebhookSecretFormat.whsec:
        var value = secret;
        const prefix = 'whsec_';
        if (value.startsWith(prefix)) {
          value = value.substring(prefix.length);
        }
        return base64.decode(value);
      case ClerkWebhookSecretFormat.raw:
        return utf8.encode(secret);
    }
  }

  /// Maps incoming headers to Standard Webhooks header names (lowercase keys).
  static Map<String, String> normalizeHeaders(
    Map<String, String> headers, {
    ClerkWebhookHeaderMode headerMode = ClerkWebhookHeaderMode.svix,
  }) {
    final lower = <String, String>{};
    for (final entry in headers.entries) {
      lower[entry.key.toLowerCase()] = entry.value.trim();
    }

    if (headerMode == ClerkWebhookHeaderMode.standard) {
      return {
        _webhookIdHeader: lower[_webhookIdHeader] ?? '',
        _webhookTimestampHeader: lower[_webhookTimestampHeader] ?? '',
        _webhookSignatureHeader: lower[_webhookSignatureHeader] ?? '',
      };
    }

    return {
      _webhookIdHeader: lower[_svixIdHeader] ?? lower[_webhookIdHeader] ?? '',
      _webhookTimestampHeader:
          lower[_svixTimestampHeader] ?? lower[_webhookTimestampHeader] ?? '',
      _webhookSignatureHeader:
          lower[_svixSignatureHeader] ?? lower[_webhookSignatureHeader] ?? '',
    };
  }

  /// Verifies [payload] and returns decoded JSON map.
  Map<String, dynamic> verify(
    String payload,
    Map<String, String> standardHeaders,
  ) {
    final msgId = standardHeaders[_webhookIdHeader] ?? '';
    final msgTimestamp = standardHeaders[_webhookTimestampHeader] ?? '';
    final msgSignature = standardHeaders[_webhookSignatureHeader] ?? '';

    if (msgId.isEmpty || msgTimestamp.isEmpty || msgSignature.isEmpty) {
      final missing = <String>[];
      if (msgId.isEmpty) missing.add(_webhookIdHeader);
      if (msgTimestamp.isEmpty) missing.add(_webhookTimestampHeader);
      if (msgSignature.isEmpty) missing.add(_webhookSignatureHeader);
      throw ClerkWebhookVerificationException.missingHeaders(missing);
    }

    if (_verifyTimestamp) {
      _verifyTimestampValue(msgTimestamp);
    }

    final expectedSignature = _sign(msgId, msgTimestamp, payload);
    final expectedValue = expectedSignature.split(',').last;

    final passedSignatures = msgSignature.split(' ');
    var matched = false;
    for (final versioned in passedSignatures) {
      final parts = versioned.split(',');
      if (parts.length < 2) continue;
      final version = parts[0];
      final signature = parts[1];
      if (version != 'v1') continue;
      if (_constantTimeEquals(signature, expectedValue)) {
        matched = true;
        break;
      }
    }

    if (!matched) {
      throw ClerkWebhookVerificationException.invalidSignature();
    }

    if (payload.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) {
      throw ClerkWebhookParseException(
        message: 'Webhook payload must be a JSON object',
      );
    }
    return decoded;
  }

  void _verifyTimestampValue(String timestampHeader) {
    final now = _clock().millisecondsSinceEpoch ~/ 1000;
    final timestamp = int.tryParse(timestampHeader);
    if (timestamp == null) {
      throw ClerkWebhookVerificationException.invalidSignature(
        'Invalid webhook timestamp header',
      );
    }

    final toleranceSeconds = _timestampTolerance.inSeconds;
    if (now - timestamp > toleranceSeconds) {
      throw ClerkWebhookVerificationException.timestampTooOld();
    }
    if (timestamp - now > toleranceSeconds) {
      throw ClerkWebhookVerificationException.timestampTooNew();
    }
  }

  String _sign(String msgId, String timestamp, String payload) {
    final toSign = '$msgId.$timestamp.$payload';
    final hmac = Hmac(sha256, _secretKeyBytes);
    final digest = hmac.convert(utf8.encode(toSign));
    final encoded = base64.encode(digest.bytes);
    return 'v1,$encoded';
  }

  static bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var result = 0;
    for (var i = 0; i < aBytes.length; i++) {
      result |= aBytes[i] ^ bBytes[i];
    }
    return result == 0;
  }
}

/// Resolves signing secret from config or environment.
String resolveSigningSecret(ClerkWebhookConfig config) {
  final explicit = config.signingSecret;
  if (explicit != null && explicit.isNotEmpty) {
    return explicit;
  }
  final fromEnv = Platform.environment[config.signingSecretEnvName];
  if (fromEnv != null && fromEnv.isNotEmpty) {
    return fromEnv;
  }
  throw ClerkWebhookVerificationException.missingSigningSecret(
    config.signingSecretEnvName,
  );
}
