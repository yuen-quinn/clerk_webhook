## 0.1.0

- Standard Webhooks / Svix signature verification (`whsec_` secrets)
- `ClerkWebhookConfig` with env secret, allowlist, parse modes, error policies
- `ClerkWebhookEvent` with `rawBody`, `raw`, `rawData`, and typed `data`
- `WebhookEvents` matching Clerk Dashboard event names
- `WebhookListener` with handler map and builder
- Unified `ClerkWebhookResult` and `ClerkWebhookHttpResponse`
- Payload models for user, session, organization, membership, invitation
