/// 主流程：accept → depart → arrive → startRepair → submitForConfirm → customerConfirm。
///
/// 扩展动作：waitForParts / resumeRepair / rework / reassign / cancel。
/// 这些不在 PDF v0.3 的主流程里，但现实外勤会遇到；先保留迁移，
/// UI 只走 `WorkOrderStateMachine.primaryActionFor`，暂不暴露。
enum WorkOrderAction {
  accept,
  depart,
  arrive,
  startRepair,
  waitForParts,
  resumeRepair,
  submitForConfirm,
  customerConfirm,
  rework,
  reassign,
  cancel,
}
