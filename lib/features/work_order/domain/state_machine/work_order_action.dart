/// 主流程：accept → depart → arrive → startRepair → submitForConfirm → customerConfirm。
///
/// 扩展动作：waitForParts / resumeRepair / rework / reassign / cancel。
/// 这些不在 PDF v0.3 的主流程里，但现实外勤会遇到；先保留迁移，
/// UI 只走 `WorkOrderStateMachine.primaryActionFor`，暂不暴露。
enum WorkOrderAction {
  accept, // 接单
  depart, // 出发
  arrive, // 到场
  startRepair, // 开始维修
  waitForParts, // 待料（扩展）
  resumeRepair, // 继续维修（扩展）
  submitForConfirm, // 提交客户确认
  customerConfirm, // 客户确认
  rework, // 返工（扩展）
  reassign, // 改派（扩展）
  cancel, // 取消（扩展）
}
