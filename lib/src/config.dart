import 'result.dart';

/// Svix (`svix-*`) or Standard Webhooks (`webhook-*`) header names.
enum ClerkWebhookHeaderMode {
  svix,
  standard,
}

/// Signing secret encoding.
enum ClerkWebhookSecretFormat {
  whsec,
  raw,
}

/// When no handler is registered for an allowed event type.
enum UnhandledEventPolicy {
  ignore,
  throwError,
}

/// How handler exceptions propagate.
enum HandlerErrorPolicy {
  propagate,
  wrap,
  swallow,
}

/// Model parsing behavior for known event types.
enum ClerkWebhookParseMode {
  strict,
  lenient,
}

/// Configuration for verification and dispatch.
class ClerkWebhookConfig {
  const ClerkWebhookConfig({
    this.signingSecret,
    this.signingSecretEnvName = 'CLERK_WEBHOOK_SIGNING_SECRET',
    this.timestampTolerance = const Duration(minutes: 5),
    this.headerMode = ClerkWebhookHeaderMode.svix,
    this.secretFormat = ClerkWebhookSecretFormat.whsec,
    this.allowedEventTypes,
    this.unhandledEventPolicy = UnhandledEventPolicy.ignore,
    this.handlerErrorPolicy = HandlerErrorPolicy.propagate,
    this.errorMode = ClerkWebhookErrorMode.result,
    this.parseMode = ClerkWebhookParseMode.strict,
    this.retainRawBody = true,
    this.verifyTimestamp = true,
    this.clock,
  });

  factory ClerkWebhookConfig.fromEnvironment({
    String signingSecretEnvName = 'CLERK_WEBHOOK_SIGNING_SECRET',
    Duration timestampTolerance = const Duration(minutes: 5),
    ClerkWebhookHeaderMode headerMode = ClerkWebhookHeaderMode.svix,
    ClerkWebhookSecretFormat secretFormat = ClerkWebhookSecretFormat.whsec,
    Set<String>? allowedEventTypes,
    UnhandledEventPolicy unhandledEventPolicy = UnhandledEventPolicy.ignore,
    HandlerErrorPolicy handlerErrorPolicy = HandlerErrorPolicy.propagate,
    ClerkWebhookErrorMode errorMode = ClerkWebhookErrorMode.result,
    ClerkWebhookParseMode parseMode = ClerkWebhookParseMode.strict,
    bool retainRawBody = true,
    bool verifyTimestamp = true,
  }) {
    return ClerkWebhookConfig(
      signingSecretEnvName: signingSecretEnvName,
      timestampTolerance: timestampTolerance,
      headerMode: headerMode,
      secretFormat: secretFormat,
      allowedEventTypes: allowedEventTypes,
      unhandledEventPolicy: unhandledEventPolicy,
      handlerErrorPolicy: handlerErrorPolicy,
      errorMode: errorMode,
      parseMode: parseMode,
      retainRawBody: retainRawBody,
      verifyTimestamp: verifyTimestamp,
    );
  }

  final String? signingSecret;
  final String signingSecretEnvName;
  final Duration timestampTolerance;
  final ClerkWebhookHeaderMode headerMode;
  final ClerkWebhookSecretFormat secretFormat;
  final Set<String>? allowedEventTypes;
  final UnhandledEventPolicy unhandledEventPolicy;
  final HandlerErrorPolicy handlerErrorPolicy;
  final ClerkWebhookErrorMode errorMode;
  final ClerkWebhookParseMode parseMode;
  final bool retainRawBody;
  final bool verifyTimestamp;

  /// Injectable clock for tests. Defaults to [DateTime.now].
  final DateTime Function()? clock;

  bool isEventAllowed(String clerkEventType) {
    final allowed = allowedEventTypes;
    if (allowed == null) return true;
    return allowed.contains(clerkEventType);
  }

  ClerkWebhookConfig copyWith({
    String? signingSecret,
    String? signingSecretEnvName,
    Duration? timestampTolerance,
    ClerkWebhookHeaderMode? headerMode,
    ClerkWebhookSecretFormat? secretFormat,
    Set<String>? allowedEventTypes,
    UnhandledEventPolicy? unhandledEventPolicy,
    HandlerErrorPolicy? handlerErrorPolicy,
    ClerkWebhookErrorMode? errorMode,
    ClerkWebhookParseMode? parseMode,
    bool? retainRawBody,
    bool? verifyTimestamp,
    DateTime Function()? clock,
  }) {
    return ClerkWebhookConfig(
      signingSecret: signingSecret ?? this.signingSecret,
      signingSecretEnvName: signingSecretEnvName ?? this.signingSecretEnvName,
      timestampTolerance: timestampTolerance ?? this.timestampTolerance,
      headerMode: headerMode ?? this.headerMode,
      secretFormat: secretFormat ?? this.secretFormat,
      allowedEventTypes: allowedEventTypes ?? this.allowedEventTypes,
      unhandledEventPolicy:
          unhandledEventPolicy ?? this.unhandledEventPolicy,
      handlerErrorPolicy: handlerErrorPolicy ?? this.handlerErrorPolicy,
      errorMode: errorMode ?? this.errorMode,
      parseMode: parseMode ?? this.parseMode,
      retainRawBody: retainRawBody ?? this.retainRawBody,
      verifyTimestamp: verifyTimestamp ?? this.verifyTimestamp,
      clock: clock ?? this.clock,
    );
  }
}
