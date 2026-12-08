# seito_fix_flow（fix_flow_app）

Flutter 外勤维修 App。

## 开发文档

- [现有流程与痛点](docs/01-current-workflow-and-pain-points.md)
- [外勤维修方案](docs/02-field-service-blueprint.md)
- [地图 SDK 合规](docs/03-map-compliance.md)
- [**App API 契约（Response / 错误码）**](docs/04-api-contract.md)
- [开发规范 skill](.devin/skills/flutter-dev-standards/SKILL.md)

## 已接入

- 真实后端（NestJS）：登录/会话恢复、工单列表与详情、状态回写（PATCH）、WebSocket 实时刷新
- 现场留证：`camera` 实时预览 + 水印（工单号/工号/时间），到场/故障/完工强制拍照上传后推进状态
- 网络层：`lib/shared/network/`（Dio 封装、错误分级、结构化日志、请求去重）
- 本地联调：Android 模拟器默认 `http://10.0.2.2:3000/api`，其他平台 `localhost`
- 详细契约见 [docs/04-api-contract.md](docs/04-api-contract.md)

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
