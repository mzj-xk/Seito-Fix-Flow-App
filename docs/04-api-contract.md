# App API 契约（给 fix_flow_app agent）

> 对齐 [`../../fix_flow_service/docs/fix_flow_service.md`](../../fix_flow_service/docs/fix_flow_service.md) §6。
> 后端目前是临时 Node/TS，之后也可能迁 Java；**App 只依赖本契约**，不依赖实现语言。

## 1. 基本约定

| 项 | 约定 |
|---|---|
| Base URL | `API_BASE_URL`（`--dart-define`），默认 `http://localhost:3000/api` |
| JSON 字段 | camelCase |
| 时间 | ISO 8601 UTC（如 `2026-12-08T10:30:00.000Z`） |
| 认证 | `Authorization: Bearer <accessToken>` |
| Content-Type | `application/json` |
| 追踪 | 响应头 `X-Trace-Id`，同时出现在响应体 `traceId` |

## 2. 统一 Response

所有接口（成功和失败）都返回同一个信封：

```json
{
  "code": 200000,
  "message": "OK",
  "data": { },
  "traceId": "0b9c7f3e-...",
  "timestamp": "2026-12-08T10:30:00.000Z"
}
```

| 字段 | 类型 | App 侧用法 |
|---|---|---|
| `code` | int | **唯一判断依据**；`200000 <= code < 300000` 为成功 |
| `message` | string | 开发者英文说明，**不要直接显示给用户** |
| `data` | object / array / null | 成功数据；失败通常为 `null` |
| `traceId` | string | 写入日志 / 错误上报，不显示给用户 |
| `timestamp` | string | ISO 8601 UTC |

**成功（200）**：

```json
{
  "code": 200000,
  "message": "OK",
  "data": {
    "accessToken": "eyJ...",
    "user": {
      "id": "u_1",
      "username": "mm",
      "displayName": "Mike Mai",
      "role": "engineer"
    }
  },
  "traceId": "0b9c7f3e-...",
  "timestamp": "2026-12-08T10:30:00.000Z"
}
```

**创建成功（201）**：`code` 为 `201000`，HTTP 201。

**失败（401）**：

```json
{
  "code": 401001,
  "message": "Incorrect username or password",
  "data": null,
  "traceId": "0b9c7f3e-...",
  "timestamp": "2026-12-08T10:30:00.000Z"
}
```

**校验失败（400）**：

```json
{
  "code": 400001,
  "message": "Validation failed",
  "data": {
    "fields": {
      "contactPhone": "contactPhone must be a string"
    }
  },
  "traceId": "0b9c7f3e-...",
  "timestamp": "2026-12-08T10:30:00.000Z"
}
```

## 3. 错误码规则：6 位 = HTTP 状态（3 位）+ 业务序号（3 位）

```
401001
└┬┘└┬┘
 │  └── 001：同一 HTTP 状态下的业务序号
 └───── 401：HTTP 状态码
```

**四条硬规则**：

1. **HTTP 状态必须和 `code` 前 3 位一致**；客户端发现不一致时记日志并按 `code` 处理。
2. `code` 发布后不能改；`message` 可能变，**App 不能依赖 `message` 文案**。
3. 新增错误沿用前缀 + 序号，不跳号、不复用。
4. App 按 `code` 映射到本地化文案（l10n），`message` 只做兜底和日志。

## 4. 错误码表

| code | HTTP | 常量名 | App 处理 |
|---|---|---|---|
| 200000 | 200 | `SUCCESS` | 正常 |
| 201000 | 201 | `CREATED` | 正常 |
| 400001 | 400 | `VALIDATION_ERROR` | 读 `data.fields`，标到表单字段 |
| 400002 | 400 | `MALFORMED_BODY` | 记日志，提示「请求异常」 |
| 400003 | 400 | `INVALID_QUERY` | 检查分页/筛选参数 |
| 401001 | 401 | `INVALID_CREDENTIALS` | 登录失败，提示账号或密码错误 |
| 401002 | 401 | `UNAUTHENTICATED` | 清 token，回登录页 |
| 401003 | 401 | `TOKEN_EXPIRED` | 清 token，回登录页 |
| 401004 | 401 | `TOKEN_INVALID` | 清 token，回登录页 |
| 403001 | 403 | `FORBIDDEN` | 提示无权限（本期不出现） |
| 404001 | 404 | `WORK_ORDER_NOT_FOUND` | 提示工单不存在，返回列表并刷新 |
| 404002 | 404 | `USER_NOT_FOUND` | 清 token，回登录页 |
| 409001 | 409 | `JOB_NO_CONFLICT` | 提示稍后重试（服务端应自动重试） |
| 409002 | 409 | `ILLEGAL_TRANSITION` | 提示状态已变化，刷新工单 |
| 409003 | 409 | `DUPLICATE_REQUEST` | 忽略重复提交，不重复提示 |
| 422001 | 422 | `BUSINESS_RULE_VIOLATION` | 提示业务规则不满足 |
| 429001 | 429 | `TOO_MANY_REQUESTS` | 提示稍后再试，禁用按钮一段时间 |
| 500001 | 500 | `INTERNAL_ERROR` | 通用错误 + traceId 日志 |
| 500002 | 500 | `DATABASE_ERROR` | 通用错误 + traceId 日志 |
| 503001 | 503 | `SERVICE_UNAVAILABLE` | 提示服务暂不可用，可重试 |

## 5. 映射到 App 的 `FailureCode`

当前 `shared/error/failure.dart` 只有登录相关和 `illegalTransition`，接入 API 时建议扩展：

```dart
enum FailureCode {
  // 已有
  accountRequired,
  passwordRequired,
  passwordTooShort,
  invalidCredentials,
  illegalTransition,
  network,
  unknown,

  // 新增（API）
  unauthenticated,
  validation,
  notFound,
  duplicateRequest,
  tooManyRequests,
  server,
}

FailureCode mapApiCode(int code) => switch (code) {
      400001 => FailureCode.validation,
      401001 => FailureCode.invalidCredentials,
      401002 || 401003 || 401004 => FailureCode.unauthenticated,
      404001 || 404002 => FailureCode.notFound,
      409002 => FailureCode.illegalTransition,
      409003 => FailureCode.duplicateRequest,
      429001 => FailureCode.tooManyRequests,
      >= 500000 => FailureCode.server,
      _ => FailureCode.unknown,
    };
```

> `message` 不进 `FailureCode`；UI 用 `context.messageFor(code)` 查 l10n。
> 新增 `FailureCode` 时同步补 `failure_l10n.dart` 和 ARB。

## 6. App 侧实现建议

### 6.1 新增文件

```
lib/shared/network/
├── api_client.dart        # Dio 封装
├── api_response.dart      # 信封解析
└── api_exception.dart     # code / message / details / traceId
```

### 6.2 信封解析

```dart
class ApiResponse<T> {
  const ApiResponse({
    required this.code,
    required this.message,
    required this.traceId,
    required this.timestamp,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? data) parse,
  ) {
    return ApiResponse<T>(
      code: json['code'] as int,
      message: json['message'] as String? ?? '',
      data: json['data'] == null ? null : parse(json['data']),
      traceId: json['traceId'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
    );
  }

  final int code;
  final String message;
  final T? data;
  final String traceId;
  final String timestamp;

  bool get isSuccess => code >= 200000 && code < 300000;
}
```

### 6.3 异常

```dart
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.details,
    this.traceId,
  });

  final int code;
  final String message;
  final Map<String, dynamic>? details;
  final String? traceId;
}
```

### 6.4 Dio 拦截器

- 请求：加 `Authorization`（有 token 时）。
- 响应：
  - 2xx：解析信封；`isSuccess == false` 也抛 `ApiException`。
  - 非 2xx：尝试解析响应体里的信封，抛 `ApiException`；解析失败则按网络/HTTP 错误处理。
  - `401002/401003/401004`：清 token + 跳登录页（由 auth 层处理）。
- 日志：记录 `method`、`path`、`status`、`code`、`traceId`；**不记录 token、密码、完整响应体**。

### 6.5 Token 存储

- 临时：`shared_preferences`（项目已有）。
- 建议：`flutter_secure_storage`。
- 登录成功存 `accessToken`；登出/401 清空。

### 6.6 替换 Mock

| 当前 | 接入后 |
|---|---|
| `FakeAuthRepository` | `HttpAuthRepository` |
| `FakeWorkOrderRepository` | `HttpWorkOrderRepository` |
| `AuthGate` 里的 `Login(FakeAuthRepository())` | `Login(HttpAuthRepository(apiClient))` |
| `WorkOrderListPage` 里的 fake repo | `HttpWorkOrderRepository(apiClient)` |

保留 `fake_*_repository.dart` 的 `MOCK DATA` 头，测试继续用。

## 7. 接口清单（App 本期用）

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/auth/login` | `{ username, password }` → `data: { accessToken, user }` |
| GET | `/auth/me` | 当前用户 |
| GET | `/work-orders` | 列表；`status` / `keyword` / `page` / `pageSize` |
| GET | `/work-orders/:id` | 详情 |
| PATCH | `/work-orders/:id/status` | 预留：App 动作回写（后续） |

**工单字段**（与 `WorkOrder` 实体一致）：

```json
{
  "id": "1",
  "jobNo": "WO-2026-001",
  "customerName": "Cafe de Coral (Central)",
  "contactName": "Mr. Chan",
  "contactPhone": "+852 9123 4567",
  "address": "Shop 101, 1/F, Central Plaza, 18 Harbour Road, Wan Chai",
  "status": "pending",
  "priority": "urgent",
  "scheduledAt": "2026-12-08T10:30:00.000Z",
  "summary": "Receipt printer keeps jamming.",
  "assigneeId": null,
  "createdAt": "2026-12-08T09:00:00.000Z",
  "updatedAt": "2026-12-08T09:00:00.000Z"
}
```

**状态值**：

`pending` / `accepted` / `enRoute` / `onSite` / `repairing` /
`waitingParts` / `awaitingCustomerConfirm` / `completed` / `cancelled`

**优先级**：`normal` / `urgent`

## 8. WebSocket（临时）

- 地址：`WS_URL`（默认 `ws://localhost:3000/ws`）
- 握手：`auth: { token }`
- 消息格式：

```json
{
  "event": "work_order.created",
  "data": { },
  "traceId": "0b9c7f3e-...",
  "timestamp": "2026-12-08T10:30:00.000Z"
}
```

- 事件：
  - `work_order.created`：新工单，App 插入列表或刷新；
  - `work_order.updated`：状态变化，更新对应工单。
- 断线重连：指数退避（1s / 2s / 5s / 10s）。
- **注意**：WebSocket 只在 App 前台可靠；生产环境需要 APNs + FCM + 厂商通道。

## 9. 接入 checklist（给 App agent）

1. `flutter pub add dio`（token 存储可加 `flutter_secure_storage`）。
2. 新增 `api_client.dart` / `api_response.dart` / `api_exception.dart`。
3. 扩展 `FailureCode` + `failure_l10n.dart` + ARB。
4. 实现 `HttpAuthRepository` / `HttpWorkOrderRepository`。
5. 在 `AuthGate` / `WorkOrderListPage` 注入真实 Repository。
6. 加 token 存储 + 401 自动登出。
7. 测试：
   - 信封解析（成功 / 失败 / 校验字段）；
   - `mapApiCode` 映射；
   - 401 清 token；
   - 登录 → 列表 → 创建（用 mock HTTP）。
8. 上线前删除 `loginDemoHint` 和 fake 数据。

## 10. 注意事项

- **不要直接显示 `message`**：用 `code` 查 l10n。
- **不要用 HTTP 200 判断成功**：以 `code` 为准，同时校验 HTTP 状态与前缀一致。
- **时间统一 UTC**：展示时用 `DateFormat` 转本地时区。
- **5xx 必须带 traceId 记日志**，方便和服务端对账。
- **日志不记 token / 密码 / 完整响应体**（遵守 `logging.md` 的 PII 规则）。
