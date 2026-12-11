# App API 契约（给 fix_flow_app agent）

> 对齐 [`../../fix_flow_service/docs/fix_flow_service.md`](../../fix_flow_service/docs/fix_flow_service.md) §6。
> 后端目前是临时 Node/TS，之后也可能迁 Java；**App 只依赖本契约**，不依赖实现语言。

## 1. 基本约定

| 项 | 约定 |
|---|---|
| Base URL | `API_BASE_URL`（`--dart-define`）；默认按平台：Android 模拟器 `http://10.0.2.2:3000/api`，其他 `http://localhost:3000/api` |
| JSON 字段 | camelCase |
| 时间 | ISO 8601 UTC（如 `2026-12-08T10:30:00.000Z`） |
| 认证 | `Authorization: Bearer <accessToken>` |
| Content-Type | `application/json` |
| 追踪 | 响应头 `X-Trace-Id`，同时出现在响应体 `traceId` |

### 1.1 本地联调地址

| 运行环境 | Base URL | 说明 |
|---|---|---|
| Android 模拟器 | `http://10.0.2.2:3000/api` | 模拟器里的 `localhost` 是模拟器自己，`10.0.2.2` 才是宿主机 |
| iOS 模拟器 | `http://localhost:3000/api` | 与宿主机共享网络 |
| 真机（同一局域网） | `http://<电脑局域网IP>:3000/api` | 后端已监听 `0.0.0.0:3000`；注意电脑防火墙 |

- 明文 HTTP 只在 debug 清单里放开（`android/app/src/debug/AndroidManifest.xml`
  的 `usesCleartextTraffic="true"`），release 走 HTTPS；
- 改地址不用改代码：`flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api
  --dart-define=WS_URL=http://192.168.1.10:3000/ws`。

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
      "displayName": "Mike Mai",
      "employeeCode": "0088001",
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
  "message": "Incorrect employee code or password",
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
| 401005 | 401 | `SESSION_REPLACED` | 账号被其他设备接管/已登出，清 token 回登录页 |
| 403001 | 403 | `FORBIDDEN` | 提示无权限（本期不出现） |
| 404001 | 404 | `WORK_ORDER_NOT_FOUND` | 提示工单不存在，返回列表并刷新 |
| 404002 | 404 | `USER_NOT_FOUND` | 清 token，回登录页 |
| 409001 | 409 | `JOB_NO_CONFLICT` | 提示稍后重试（服务端应自动重试） |
| 409002 | 409 | `ILLEGAL_TRANSITION` | 提示状态已变化，刷新工单 |
| 409003 | 409 | `DUPLICATE_REQUEST` | 忽略重复提交，不重复提示 |
| 409004 | 409 | `ACCOUNT_IN_USE` | 工号已在其他设备登录，弹确认接管 |
| 422001 | 422 | `BUSINESS_RULE_VIOLATION` | 提示业务规则不满足 |
| 422002 | 422 | `CUSTOMER_SUSPENDED` | 客户暂停，不能建单 |
| 422003 | 422 | `PHOTO_REQUIRED` | 缺少对应场景照片；App 重新打开水印相机 |
| 429001 | 429 | `TOO_MANY_REQUESTS` | 提示稍后再试，禁用按钮一段时间 |
| 500001 | 500 | `INTERNAL_ERROR` | 通用错误 + traceId 日志 |
| 500002 | 500 | `DATABASE_ERROR` | 通用错误 + traceId 日志 |
| 503001 | 503 | `SERVICE_UNAVAILABLE` | 提示服务暂不可用，可重试 |

## 5. 映射到 App 的 `FailureCode`

**已实现**（`lib/shared/error/failure.dart` + `lib/shared/network/api_error_codes.dart`）：

```dart
enum FailureCode {
  // 本地校验
  accountRequired,
  passwordRequired,
  passwordTooShort,

  // 业务
  invalidCredentials,
  illegalTransition,
  validation,
  unauthenticated,
  forbidden,
  notFound,
  conflict,
  businessRule,
  photoRequired,
  tooManyRequests,

  // 传输
  network,
  timeout,
  server,

  unknown,
}
```

映射规则：

```dart
FailureCode failureCodeForApiCode(int? code) => switch (code) {
      400001 || 400002 || 400003 => FailureCode.validation,
      401001 => FailureCode.invalidCredentials,
      401002 || 401003 || 401004 => FailureCode.unauthenticated,
      403001 => FailureCode.forbidden,
      404001 || 404002 || 404003 => FailureCode.notFound,
      409001 || 409002 || 409003 => FailureCode.conflict,
      422001 => FailureCode.businessRule,
      422003 => FailureCode.photoRequired,
      429001 => FailureCode.tooManyRequests,
      >= 500000 => FailureCode.server,
      _ => FailureCode.unknown,   // 未知码兜底，绝不抛未捕获异常
    };
```

传输层单独区分，**不依赖 code**：

| 情况 | `ApiErrorKind` | `FailureCode` | 含义 |
|---|---|---|---|
| 连接失败 / DNS / socket | `network` | `network` | **本地网络问题** |
| 连接/收发超时 | `timeout` | `timeout` | **本地网络问题** |
| 服务端 5xx 或信封 5xx | `server` | `server` | **服务器问题** |
| 4xx 业务码 | `business` | 由 code 映射 | 业务问题 |
| 主动取消 | `canceled` | 不提示 | 页面销毁等 |

> UI 一律 `context.messageFor(code)` 查 l10n；`message` 只进日志。
> 新增 `FailureCode` 时必须同步 `failure_l10n.dart` 和三个 ARB。

## 6. App 侧实现（已完成）

### 6.1 文件

```
lib/shared/
├── network/
│   ├── api_client.dart        # Dio 封装：信封解包、错误归一、日志、请求去重
│   ├── api_envelope.dart      # ApiEnvelope / Paginated 解析
│   ├── api_error_codes.dart   # 6 位码常量 + FailureCode 映射（未知码兜底）
│   ├── api_exception.dart     # network / timeout / server / business / canceled
│   ├── api_config.dart        # API_BASE_URL（--dart-define）+ 超时
│   └── api_logger.dart        # 结构化日志（Console / Noop）
├── auth/session_store.dart    # token + user 持久化（shared_preferences）
└── utils/
    ├── debouncer.dart         # 输入防抖（可 flush / cancel）
    └── throttler.dart         # 按钮节流（下拉刷新、重试）
```

数据层：

```
lib/features/auth/data/
├── dto/user_dto.dart
└── repositories/http_auth_repository.dart

lib/features/work_order/data/
├── dto/work_order_dto.dart
└── repositories/http_work_order_repository.dart
```

装配：`lib/app/di.dart`（`AppDependencies.production()`），`main.dart` 只负责 `runApp`。

### 6.2 请求行为

| 能力 | 实现 |
|---|---|
| 信封解包 | 非信封响应（网关 HTML / 截断）按 HTTP 状态归类，不抛原始异常 |
| 业务错误 | 信封 `code` 不在 `[200000, 300000)` → `ApiException(kind: business/server)` |
| 未知错误码 | `FailureCode.unknown` 兜底，UI 显示「发生错误，请稍后重试」 |
| 本地 vs 服务器 | `network` / `timeout` vs `server`，提示文案不同（`errorNetwork` / `errorTimeout` / `errorServer`） |
| 请求去重 | 相同 `METHOD path?query` 的并发 GET 只发一次，共享同一个 Future |
| 按钮节流 | 列表下拉刷新 / 重试 `Throttler(500ms)`；登录、刷新、状态流转本身用 `droppable()` |
| 输入防抖 | `Debouncer`（300ms 级别，后续搜索框直接复用） |
| 超时 | connect 10s / send 15s / receive 15s（`ApiConfig`） |
| 取消 | Dio `CancelToken`（预留；页面销毁时调用方取消） |

### 6.3 日志（不落文件）

`ConsoleApiLogger` 输出单行结构化日志：

```
[api] DEBUG request method=GET path=/work-orders queryKeys=page,pageSize hasBody=false
[api] DEBUG response method=GET path=/work-orders status=200 code=200000 traceId=88d0… durationMs=13
[api] WARN response.failed method=GET path=/work-orders kind=network code=- status=- traceId=- durationMs=5001
[api] WARN workOrder.status.localOnly orderId=… to=accepted
```

红线（见 `logging.md` §7）：

- **不记** `Authorization`、密码、token、完整响应体；
- query / body 只记**字段名**，不记值（客户名、电话、地址都在值里）；
- 失败必带 `kind` / `code` / `status` / `traceId` / `durationMs`，5xx 用 `error` 级。

### 6.3.1 会话恢复（已接入）

启动时 `AuthGate` 先进入 `AuthRestoring`（启动页），`RestoreSession` 用例：

| 情况 | 行为 |
|---|---|
| 无 token | 回登录页 |
| token 有效（`/auth/me` 200） | 直接进工单列表，并刷新本地缓存的显示名 |
| `401002/003/004` | 清 SessionStore → 登录页 |
| 网络失败 / 5xx | **保留 token** → 登录页（下次启动再试，避免断网即登出） |

### 6.3.2 状态时间线（已接入）

`GET /work-orders/:id/history` → `WorkOrderHistoryItem[]`（升序）。
详情页在「问题描述」下方展示：动作（本地化，未知动作回退原值）、状态迁移、操作人、备注、时间。
状态回写成功后自动重新拉取时间线。

### 6.4 Token 存储

`SharedPreferencesSessionStore`（临时方案）：登录成功写 token + user，登出/401 清空。
上线前换 `flutter_secure_storage`，只需替换 `SessionStore` 实现。

- 登出（`AuthLogoutRequested` → `Logout` usecase）先 `SessionStore.clear()`，再回登录页；
- 任何请求返回 `401002` / `401003` / `401004` 时，`ApiClient` 通过
  `SessionExpiryNotifier` 通知 `AuthGate` 统一登出；具体 feature 不再各自判断 401。
- `401001`（账号/密码错误）不会触发登出，只作为登录失败提示。

### 6.5 Mock 清理

- `lib/features/*/data/repositories/fake_*_repository.dart` **已删除**；
- 测试夹具移到 `test/support/`，仍带 `MOCK DATA` 头，只被测试引用；
- `test/architecture/mock_marker_test.dart` 仍守卫「lib 内若出现 fake 必须带标记」。

### 6.6 状态回写（已接入）

`PATCH /work-orders/:id/status`，body `{ "action": "<动作名>", "remark": "可选" }`。

- `HttpWorkOrderRepository.updateStatus` 传的是**动作**，不是目标状态；目标状态由服务端状态机决定；
- 服务端在事务里「行锁 → 校验迁移 → 更新状态 → 写 `work_order_status_changes`」，
  成功后广播 `work_order.updated`；
- 非法迁移返回 `409002`（并发抢锁失败也算），App 映射成 `FailureCode.conflict`，
  详情页提示「数据已变化，请刷新后重试」；
- App 端 `WorkOrderStateMachine` 仍保留，用于**提前拦截**（少发一次请求）；
  **两端迁移表必须同步修改**，服务端为准。

### 6.7 账号占用与心跳（已接入）

- 登录默认 `takeover=false`；同工号不同设备已有活跃会话 → `409004`。
- App 弹窗确认后带 `takeover=true` 重试；旧设备下次心跳收到 `401005`，清 token 回登录页。
- 前台每 60 秒调 `POST /auth/heartbeat`；会话租约 3 分钟。
- 登出调 `POST /auth/logout`；旧 token 没有 `sid` 会被 `401005` 拒绝，需要重新登录。

### 6.8 现场照片留证（已接入）

`arrive` / `startRepair` / `submitForConfirm` 是**强制拍照**动作：App 先弹水印相机 → 上传照片 → 再调状态接口。

| action | 必需 `scene` |
|---|---|
| `arrive` | `arrive` |
| `startRepair` | `fault` |
| `submitForConfirm` | `complete` |

**上传**：`POST /work-orders/:id/media`，`multipart/form-data`

| 字段 | 必填 | 说明 |
|---|---|---|
| `file` | 是 | JPEG / PNG / WebP，≤10 MB |
| `scene` | 是 | `arrive` / `fault` / `complete` |
| `capturedAt` | 否 | ISO 8601 UTC；缺省用上传时间 |

- 成功 `201000`；同工单+场景+`sha256` 已存在返回 `200000` + 已有记录（重试安全）；
- `url` 是相对路径，展示时用 `API_BASE_URL` 去掉 `/api` 拼接；读取免鉴权；
- 缺照片推进状态 → `422003`，映射 `FailureCode.photoRequired`。

**App 实现**：

- `camera` 实时预览；`WidgetsBindingObserver` 在 `inactive/paused` 释放相机、`resumed` 重建；
- 水印内容语言中立：第一行 `工单号  工号`，第二行本地 `yyyy-MM-dd HH:mm:ss`，不带中文标签、不含经纬度；
- 水印颜色由 `WatermarkColorResolver` 从照片底部区域采样，按 WCAG 对比度（≥4.5:1）在黑底白字/白底黑字间选择；
- 拍照后先展示合成结果，可**重拍**，满意后点「上传并继续」；
- `WorkOrderDetailBloc` 收到动作时先 emit `photoRequest`，UI 打开相机；上传成功后才调 `PATCH /status`；
- Android 需要 `CAMERA` 权限（运行时由相机插件申请）；iOS 仅保留 `NSCameraUsageDescription` 与 TODO，本期不验收。

## 7. 接口清单（App 本期用）

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/auth/login` | `{ employeeCode, password, deviceId, clientType, takeover? }` → `data: { accessToken, user }`；冲突 `409004` |
| POST | `/auth/heartbeat` | 60s 心跳；被接管 `401005` |
| POST | `/auth/logout` | 撤销当前会话 |
| GET | `/auth/me` | 当前用户 |
| GET | `/work-orders` | 列表（App 带 `assigneeScope=mine_or_unassigned`）；`status` / `keyword` / `page` / `pageSize` |
| GET | `/parts` | 零件库存查询（keyword/page/pageSize）；App 从工单列表菜单进入 |
| GET | `/work-orders/:id` | 详情 |
| GET | `/work-orders/:id/media` | 现场照片列表（按 `capturedAt` 升序） |
| POST | `/work-orders/:id/media` | 上传现场照片（multipart：`file` / `scene` / `capturedAt?`） |
| PATCH | `/work-orders/:id/status` | 动作回写：`{ action, remark? }` → 完整工单；非法流转 `409002`，缺照片 `422003` |

**工单字段**（与 `WorkOrder` 实体一致；`customerId` 为新增，其余客户字段由服务端 join 补全）：

```json
{
  "id": "1",
  "jobNo": "WO-2026-001",
  "customerName": "Cafe de Coral (Central)",
  "contactName": "Mr. Chan",
  "contactPhone": "+852 9123 4567",
  "address": "Shop 101, 1/F, Central Plaza, 18 Harbour Road, Wan Chai",
  "status": "pending",
  "serviceType": "onSite",
  "priority": "urgent",
  "scheduledAt": "2026-12-08T10:30:00.000Z",
  "summary": "Receipt printer keeps jamming.",
  "assigneeId": null,
  "assigneeEmployeeCode": null,
  "assigneeName": null,
  "createdAt": "2026-12-08T09:00:00.000Z",
  "updatedAt": "2026-12-08T09:00:00.000Z"
}
```

**状态值**：

`pending` / `accepted` / `enRoute` / `onSite` / `repairing` /
`waitingParts` / `awaitingCustomerConfirm` / `completed` / `cancelled`

**优先级**：`normal` / `urgent`
**维修方式**：`remote`（远程）/ `onSite`（现场）；缺失或未知值按 `onSite` 处理

## 8. WebSocket（已接入）

- 地址：`WS_URL`（`--dart-define`，默认 `http://localhost:3000/ws`；Socket.IO 命名空间 `/ws`）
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
  - `work_order.created`：新工单，插入列表顶部；
  - `work_order.updated`：状态变化（App 回写成功后服务端广播），替换对应行。
- 断线重连：指数退避 1s / 2s / 5s / 10s，上限 10s（`workOrderSocketBackoffMs`）。
- 实现位置：`features/work_order/data/realtime/work_order_socket.dart`
  - `parseWorkOrderEvent` 解析消息，未知事件/坏数据只记日志、不抛异常；
  - 首次 `watchChanges()` 订阅时才连接（即登录后），登出时 `Logout` 回调 `socket.disconnect()`；
  - 连接失败/断开会按退避重连，`auth_error` 直接断开不重连（token 失效交给 401 流程）。
- Bloc 合并规则（`WorkOrderListBloc`）：
  - `created`：列表顶部插入（已存在则忽略），同时通过 `createdOrders` 流通知 UI，
    列表页弹 SnackBar「新工单 WO-2026-xxx」；
  - `updated`：按 `id` 替换，找不到则忽略；
  - 列表尚未加载完成时收到的推送直接丢弃（首次加载会带上最新数据）。

> **生产注意**：WebSocket 只在 App 前台可靠；App 被杀/后台需要 APNs + FCM + 厂商通道。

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
- **照片上传用 multipart**：`ApiClient.post(..., dedupe: false)`，避免两次不同照片被请求去重合并。
