import 'dart:async';

import '../models/clerk_webhook_event.dart';
import 'webhook_events.dart';
import 'config.dart';
import 'error_context.dart';
import 'exceptions.dart';
import 'result.dart';
import 'verify.dart';

typedef ClerkWebhookHandler = FutureOr<void> Function(ClerkWebhookEvent event);

/// Verifies, parses, and dispatches Clerk webhooks to handlers keyed by Clerk `type`.
/// 验签、解析并按 Clerk 事件类型分发 webhook。
class WebhookListener {
  WebhookListener({
    required ClerkWebhookConfig config,
    Map<String, ClerkWebhookHandler>? handlers,
    this.onEvent,
    this.onError,
    ClerkWebhookVerifier? verifier,
  })  : config = config,
        _handlers = Map.from(handlers ?? {}),
        _verifier = verifier ?? ClerkWebhookVerifier(config);

  static WebhookListenerBuilder builder(ClerkWebhookConfig config) =>
      WebhookListenerBuilder(config);

  final ClerkWebhookConfig config;
  final Map<String, ClerkWebhookHandler> _handlers;
  final ClerkWebhookVerifier _verifier;

  final ClerkWebhookHandler? onEvent;
  final ClerkWebhookErrorCallback? onError;

  /// Registers a handler for a Clerk event type string, e.g. `user.created`.
  void on(String clerkEventType, ClerkWebhookHandler handler) {
    _handlers[clerkEventType] = handler;
  }

  void onType(WebhookEventType type, ClerkWebhookHandler handler) {
    _handlers[type.clerkType] = handler;
  }

  /// Verifies, optionally filters, dispatches, and returns a [ClerkWebhookResult].
  Future<ClerkWebhookResult> handle({
    required String rawBody,
    required Map<String, String> headers,
  }) async {
    try {
      final event = _verifier.verify(rawBody: rawBody, headers: headers);
      final svixId = event.metadata.svixId;

      if (!config.isEventAllowed(event.type)) {
        return ClerkWebhookSkipped(
          clerkEventType: event.type,
          event: event,
          svixId: svixId,
        );
      }

      await onEvent?.call(event);

      final handler = _handlers[event.type];
      if (handler == null) {
        if (config.unhandledEventPolicy == UnhandledEventPolicy.throwError) {
          throw ClerkWebhookUnhandledEventException(event.type);
        }
        return ClerkWebhookSuccess(
          event: event,
          svixId: svixId,
          handlerInvoked: false,
        );
      }

      try {
        await handler(event);
      } catch (error, stackTrace) {
        switch (config.handlerErrorPolicy) {
          case HandlerErrorPolicy.propagate:
          case HandlerErrorPolicy.wrap:
            throw ClerkWebhookHandlerException(
              clerkEventType: event.type,
              error: error,
              stackTrace: stackTrace,
            );
          case HandlerErrorPolicy.swallow:
            _notifyError(
              ClerkWebhookHandlerException(
                clerkEventType: event.type,
                error: error,
                stackTrace: stackTrace,
              ),
              rawBody: rawBody,
              headers: headers,
              event: event,
            );
            return ClerkWebhookSuccess(
              event: event,
              svixId: svixId,
              handlerInvoked: true,
            );
        }
      }

      return ClerkWebhookSuccess(
        event: event,
        svixId: svixId,
        handlerInvoked: true,
      );
    } on ClerkWebhookException catch (e) {
      _notifyError(
        e,
        rawBody: config.retainRawBody ? rawBody : null,
        headers: headers,
      );
      if (config.errorMode == ClerkWebhookErrorMode.throwOnError) {
        rethrow;
      }
      return ClerkWebhookFailure(e);
    }
  }

  void _notifyError(
    ClerkWebhookException error, {
    String? rawBody,
    required Map<String, String> headers,
    ClerkWebhookEvent? event,
  }) {
    onError?.call(
      error,
      ClerkWebhookErrorContext(
        rawBody: rawBody,
        raw: event?.raw,
        rawData: event?.rawData,
        headers: headers,
        clerkEventType: event?.type,
        svixId: event?.metadata.svixId,
      ),
    );
  }
}

/// 链式注册 `on('user.created', ...)` 并构建 [WebhookListener]。
class WebhookListenerBuilder {
  WebhookListenerBuilder(this.config);

  final ClerkWebhookConfig config;
  final _handlers = <String, ClerkWebhookHandler>{};
  ClerkWebhookHandler? _onEvent;
  ClerkWebhookErrorCallback? _onError;

  WebhookListenerBuilder on(
    Object clerkEventType,
    ClerkWebhookHandler handler,
  ) {
    final key = clerkEventType is WebhookEventType
        ? clerkEventType.clerkType
        : clerkEventType.toString();
    _handlers[key] = handler;
    return this;
  }

  WebhookListenerBuilder onEvent(ClerkWebhookHandler handler) {
    _onEvent = handler;
    return this;
  }

  WebhookListenerBuilder onError(ClerkWebhookErrorCallback callback) {
    _onError = callback;
    return this;
  }

  WebhookListener build() => WebhookListener(
        config: config,
        handlers: _handlers,
        onEvent: _onEvent,
        onError: _onError,
      );
}
