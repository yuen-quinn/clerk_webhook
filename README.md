# clerk_webhook

面向 **Dart 后端** 的 Clerk Webhook 库：验证 Svix / Standard Webhooks 签名、解析事件（原始 JSON + 强类型模型），并按 Clerk 官方事件名（如 `user.created`）分发到业务 Handler。

适用于 Shelf、Dart Frog、`dart:io` HttpServer、Serverpod 等——库不绑定 HTTP 框架，由你在路由中读取 **原始请求体** 后调用本库。

## 功能

- 可配置签名密钥、时间窗、Header 模式、事件白名单
- 每个事件同时提供 **`rawBody` / `raw` / `rawData` / `data`**（原始数据与模型数据）
- 事件类型与 [Clerk Dashboard](https://dashboard.clerk.com) 完全一致（`user.created`、`organizationMembership.created` 等）
- 统一错误：`ClerkWebhookResult` + `ClerkWebhookHttpResponse`（400 / 500 映射）
- 框架无关，零 Flutter 依赖

## 安装

```yaml
dependencies:
  clerk_webhook: ^0.1.0
```

```bash
dart pub get
```

在 [Clerk Dashboard → Webhooks](https://dashboard.clerk.com) 创建端点，复制 **Signing Secret**（`whsec_...`），并配置环境变量：

```bash
export CLERK_WEBHOOK_SIGNING_SECRET=whsec_xxxx
```

## 快速开始

```dart
import 'package:clerk_webhook/clerk_webhook.dart';

final config = ClerkWebhookConfig.fromEnvironment(
  allowedEventTypes: {
    WebhookEvents.user.created,
    WebhookEvents.user.updated,
    WebhookEvents.user.deleted,
  },
);

final listener = WebhookListener(
  config: config,
  onError: (error, ctx) {
    print('${error.code}: ${error.message} (svix-id: ${ctx.svixId})');
  },
  handlers: {
    WebhookEvents.user.created: (event) async {
      final user = event.data! as UserPayload;
      await db.upsert(clerkId: user.id, email: user.primaryEmail);
      // Clerk 新字段尚未进模型时，可读 rawData
      final meta = event.rawData['public_metadata'];
    },
    WebhookEvents.user.updated: (event) async {
      await db.upsertFromClerk(event.data! as UserPayload);
    },
    WebhookEvents.user.deleted: (event) async {
      final d = event.data! as DeletedObjectPayload;
      await db.deleteByClerkId(d.id);
    },
  },
);

// 在 HTTP 路由中（伪代码）：
Future<void> handleWebhook(String rawBody, Map<String, String> headers) async {
  final result = await listener.handle(rawBody: rawBody, headers: headers);
  final http = ClerkWebhookHttpResponse.fromResult(result);
  // 返回 http.statusCode 与 http.body
}
```

### 重要：必须使用原始 Body

验签依赖 **未经改动的 POST 原始字符串**。请勿先 `jsonDecode` 再 `jsonEncode`，也不要在验签前用 `express.json()` 类中间件改写 body，否则签名会失败。

```dart
// ✅ 正确
final raw = await request.readAsString();
await listener.handle(rawBody: raw, headers: headers);

// ❌ 错误
final map = jsonDecode(await request.readAsString());
final raw = jsonEncode(map); // 签名可能对不上
```

## 链式注册 Handler

```dart
final listener = WebhookListener.builder(config)
  ..on(WebhookEvents.user.created, handleUserCreated)
  ..on(WebhookEvents.user.updated, handleUserUpdated)
  ..onError((e, ctx) => log.warning(e.message));
```

推荐使用 `WebhookEvents.user.created` 等形式（与 Clerk `type` 一一对应，编译期常量）；也可直接写字符串 `'user.created'`。

## 仅验签与解析

```dart
final event = verifyWebhook(
  rawBody: raw,
  headers: headers,
  config: ClerkWebhookConfig(signingSecret: secret),
);

print(event.type);       // user.created
print(event.rawData);     // Map<String, dynamic>
print(event.data);        // UserPayload?（已知类型时）
print(event.rawBody);     // 原始 body（retainRawBody: true 时）
```

## 配置项

| 选项 | 默认值 | 说明 |
|------|--------|------|
| `signingSecret` | — | Dashboard 中的 `whsec_...` |
| `signingSecretEnvName` | `CLERK_WEBHOOK_SIGNING_SECRET` | 未传 secret 时读环境变量 |
| `timestampTolerance` | 5 分钟 | 防重放时间窗 |
| `headerMode` | `svix` | `svix` 或 `standard`（`webhook-*`） |
| `allowedEventTypes` | 全部 | 白名单，仅处理列出的 Clerk `type` |
| `parseMode` | `strict` | `lenient`：模型解析失败仍保留 `rawData` |
| `retainRawBody` | `true` | 是否在事件上保留原始 body 字符串 |
| `errorMode` | `result` | `throwOnError`：失败时直接抛异常 |
| `handlerErrorPolicy` | `propagate` | Handler 异常：`propagate` / `wrap` / `swallow` |
| `unhandledEventPolicy` | `ignore` | 无对应 Handler 时忽略或抛错 |

## 事件数据说明

| 字段 | 含义 |
|------|------|
| `rawBody` | 用于验签的原始 POST 内容 |
| `raw` | 完整 JSON：`{ type, object, data, event_attributes? }` |
| `rawData` | 仅 `data` 节点，字段名与 Clerk 一致 |
| `data` | 强类型：`UserPayload`、`OrganizationPayload` 等 |
| `hasTypedData` | 是否已成功解析为模型 |
| `metadata.svixId` | 消息 ID，可用于幂等去重 |

## HTTP 状态码映射

使用 `ClerkWebhookHttpResponse.fromResult(result)`：

| 情况 | 状态码 |
|------|--------|
| 处理成功 / 事件被跳过（不在白名单） | 200 |
| 验签失败、缺少密钥、JSON 无效、未处理事件（策略为 throw） | 400 |
| 业务 Handler 抛错（`propagate` / `wrap`） | 500 |

验签失败应返回 **400**（Svix 不会按业务逻辑重试）；业务失败返回 **500** 可触发 Svix 重试。

## 幂等建议

Clerk 通过 Svix 投递，失败会重试。建议用 `metadata.svixId` 或 `event.type` + `data.id` 做去重：

```dart
final cache = WebhookIdempotencyCache();
if (cache.seen(event.metadata.svixId)) return;
cache.mark(event.metadata.svixId);
```

同时处理 `user.created` 与 `user.updated`（upsert），避免只监听 `created` 导致重复或漏更新。

## v0.1 支持的事件类型

通过 `WebhookEvents` 按资源分组访问：

```dart
WebhookEvents.user.created          // 'user.created'
WebhookEvents.organization.updated  // 'organization.updated'
WebhookEvents.organizationMembership.deleted
```

- **用户**：`WebhookEvents.user.created` / `.updated` / `.deleted`
- **会话**：`WebhookEvents.session.*`
- **组织**：`WebhookEvents.organization.*`
- **成员**：`WebhookEvents.organizationMembership.*`
- **邀请**：`WebhookEvents.organizationInvitation.*`

未建模的类型会解析为 `ClerkWebhookGenericEvent`，可通过 `rawData` 访问全部字段。

## 示例

运行示例（需设置 `CLERK_WEBHOOK_SIGNING_SECRET`）：

```bash
dart run example/clerk_webhook_example.dart
```

## 相关链接

- [Clerk Webhooks 文档](https://clerk.com/docs/guides/development/webhooks/overview)
- [Standard Webhooks 规范](https://github.com/standard-webhooks/standard-webhooks)

## 许可证

以仓库许可证为准。
