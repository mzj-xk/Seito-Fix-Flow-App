// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '維修部工程師登入';

  @override
  String get loginSubtitle => '登入後接收及管理維修工單';

  @override
  String get loginAccountLabel => '工號';

  @override
  String get loginAccountHint => '請輸入工號';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginPasswordHint => '請輸入密碼';

  @override
  String get loginButton => '登入';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get loginForgotPasswordTitle => '忘記密碼';

  @override
  String get loginForgotPasswordMessage => '請聯絡調度或管理員重設密碼。';

  @override
  String get loginShowPassword => '顯示密碼';

  @override
  String get loginHidePassword => '隱藏密碼';

  @override
  String get loginDemoHint =>
      '演示帳號 — 工號：0088001 · 密碼：123456（工程師）、工號：0088005 · 密碼：123456（工程師）';

  @override
  String get commonClose => '關閉';

  @override
  String get commonLanguage => '語言';

  @override
  String get commonCopy => '複製';

  @override
  String get commonCopied => '已複製';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '維修工單';

  @override
  String homeWelcome(String name) {
    return '歡迎，$name';
  }

  @override
  String get homeLogout => '登出';

  @override
  String get homeEmptyTitle => '暫無工單';

  @override
  String get homeEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get workOrderTitle => '維修工單';

  @override
  String get workOrderFilterAll => '全部';

  @override
  String get workOrderFilterPending => '待接單';

  @override
  String get workOrderFilterInProgress => '進行中';

  @override
  String get workOrderFilterCompleted => '已完成';

  @override
  String get workOrderStatusPending => '待接單';

  @override
  String get workOrderStatusAccepted => '已接單';

  @override
  String get workOrderStatusEnRoute => '前往中';

  @override
  String get workOrderStatusOnSite => '已到場';

  @override
  String get workOrderStatusRepairing => '維修中';

  @override
  String get workOrderStatusWaitingParts => '待料';

  @override
  String get workOrderStatusAwaitingCustomerConfirm => '待客戶確認';

  @override
  String get workOrderStatusCompleted => '已完成';

  @override
  String get workOrderStatusCancelled => '已取消';

  @override
  String get workOrderPriorityUrgent => '急件';

  @override
  String get workOrderEmptyTitle => '暫無工單';

  @override
  String get workOrderEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get workOrderErrorTitle => '工單載入失敗';

  @override
  String get workOrderRetry => '重試';

  @override
  String get workOrderDetailTitle => '工單詳情';

  @override
  String get workOrderJobNo => '工單編號';

  @override
  String get workOrderCustomer => '客戶';

  @override
  String get workOrderContact => '聯絡人';

  @override
  String get workOrderAddress => '地址';

  @override
  String get workOrderSummary => '問題';

  @override
  String get workOrderScheduledAt => '預約時間';

  @override
  String get workOrderStatusLabel => '狀態';

  @override
  String get workOrderActionAccept => '接單';

  @override
  String get workOrderActionDepart => '出發';

  @override
  String get workOrderActionArrive => '到場';

  @override
  String get workOrderActionStartRepair => '開始維修';

  @override
  String get workOrderActionWaitForParts => '待料';

  @override
  String get workOrderActionResumeRepair => '繼續維修';

  @override
  String get workOrderActionSubmitForConfirm => '提交客戶確認';

  @override
  String get workOrderActionCustomerConfirm => '客戶確認';

  @override
  String get workOrderActionRework => '返工';

  @override
  String get workOrderActionReassign => '改派';

  @override
  String get workOrderActionCancel => '取消';

  @override
  String get errorIllegalTransition => '目前狀態不允許此操作';

  @override
  String get errorAccountRequired => '請輸入帳號';

  @override
  String get errorPasswordRequired => '請輸入密碼';

  @override
  String get errorPasswordTooShort => '密碼至少 6 位';

  @override
  String get errorInvalidCredentials => '帳號或密碼錯誤';

  @override
  String get errorNetwork => '網路錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生錯誤，請稍後再試';

  @override
  String get errorValidation => '提交內容有誤，請檢查後重試';

  @override
  String get errorUnauthenticated => '登入已失效，請重新登入';

  @override
  String get errorForbidden => '沒有操作權限';

  @override
  String get errorNotFound => '資料不存在或已被刪除';

  @override
  String get errorConflict => '資料已變更，請重新整理後重試';

  @override
  String get errorBusinessRule => '目前狀態不允許此操作';

  @override
  String get errorTooManyRequests => '操作過於頻繁，請稍後再試';

  @override
  String get errorTimeout => '請求逾時，請檢查網路後重試';

  @override
  String get errorServer => '伺服器異常，請稍後重試';

  @override
  String workOrderNewArrived(String jobNo) {
    return '新工單 $jobNo 已送達';
  }

  @override
  String get workOrderTimeline => '狀態時間線';

  @override
  String get workOrderTimelineEmpty => '暫無狀態變更';

  @override
  String get workOrderServiceType => '維修方式';

  @override
  String get workOrderServiceTypeRemote => '遠端維修';

  @override
  String get workOrderServiceTypeOnSite => '現場維修';

  @override
  String get workOrderPhotoTitle => '現場照片';

  @override
  String get workOrderPhotoSceneArrive => '到場';

  @override
  String get workOrderPhotoSceneFault => '故障';

  @override
  String get workOrderPhotoSceneComplete => '完工';

  @override
  String get workOrderPhotoHint => '照片會加上工單號、工號與拍攝時間水印。';

  @override
  String get workOrderPhotoCapture => '拍照';

  @override
  String get workOrderPhotoRetake => '重拍';

  @override
  String get workOrderPhotoUpload => '上傳並繼續';

  @override
  String get workOrderPhotoCapturing => '處理中…';

  @override
  String get workOrderPhotoCameraDenied => '需要相機權限才能拍照，請在系統設定中允許後重試。';

  @override
  String get workOrderPhotoCameraFailed => '相機啟動失敗，請重試。';

  @override
  String get workOrderPhotoRenderFailed => '照片處理失敗，請重拍。';

  @override
  String get errorPhotoRequired => '請先拍攝對應場景的照片';

  @override
  String get commonRetry => '重試';

  @override
  String get workOrderSearchHint => '搜尋工單號、客戶或地址';

  @override
  String get workOrderSearchClear => '清除搜尋';

  @override
  String get workOrderSearchEmpty => '沒有符合的工單';

  @override
  String get workOrderSelectPrompt => '選擇左側工單查看詳情';

  @override
  String get themeSwitchToDark => '切換到深色';

  @override
  String get themeSwitchToLight => '切換到淺色';

  @override
  String get errorAccountInUse => '此工號已在另一台裝置登入';

  @override
  String get errorSessionReplaced => '此帳號已在其他裝置登入';

  @override
  String get loginAccountInUseTitle => '工號已在其他裝置登入';

  @override
  String get loginAccountInUseMessage => '繼續登入會讓另一台裝置下線。';

  @override
  String get loginTakeoverConfirm => '繼續並讓舊裝置下線';

  @override
  String get loginTakeoverCancel => '取消';

  @override
  String get workOrderCall => '撥打';

  @override
  String get workOrderCallFailed => '無法開啟撥號程式';

  @override
  String workOrderDuration(String duration) {
    return '用時 $duration';
  }

  @override
  String workOrderDurationHours(int hours) {
    return '$hours小時';
  }

  @override
  String workOrderDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String workOrderDurationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get workOrderUnassigned => '未指派';

  @override
  String workOrderAssignedBody(String employeeCode, String displayName) {
    return '已指派給你（$employeeCode - $displayName）負責';
  }

  @override
  String get partsTitle => '零件庫存';

  @override
  String get partsSearchHint => '搜尋零件編號或名稱';

  @override
  String get partsEmpty => '暫無零件';

  @override
  String get partsStock => '庫存';

  @override
  String get partsClear => '清除搜尋';

  @override
  String get partUnitPcs => '個';

  @override
  String get partUnitRoll => '捲';

  @override
  String get partUnitPiece => '件';

  @override
  String get partUnitSet => '套';

  @override
  String get partUnitBox => '盒';

  @override
  String get partUnitMeter => '公尺';

  @override
  String get partCategoryPrinter => '打印機';

  @override
  String get partCategoryConsumable => '耗材';

  @override
  String get partCategoryAccessory => '配件';

  @override
  String get partCategoryPayment => '支付設備';

  @override
  String get partCategoryPower => '電源';

  @override
  String get partCategoryCable => '線材';

  @override
  String get homeTabWorkOrders => '工單';

  @override
  String get homeTabParts => '零件';

  @override
  String get workOrderPartsTitle => '所需零件';

  @override
  String get workOrderPartsConfirmTitle => '出發前確認攜帶零件';

  @override
  String get workOrderPartsConfirmHint => '請確認每一項已攜帶的零件。';

  @override
  String workOrderPartsConfirmPending(int count) {
    return '還需確認 $count 項';
  }

  @override
  String get workOrderPartsConfirmAction => '確認攜帶並出發';

  @override
  String get workOrderPartsConfirmCancel => '取消';

  @override
  String get workOrderPartsConfirmReady => '已全部確認';

  @override
  String workOrderPartsCount(int count) {
    return '需帶 $count 種零件';
  }
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '维修部工程师登录';

  @override
  String get loginSubtitle => '登录后接收和管理维修工单';

  @override
  String get loginAccountLabel => '工号';

  @override
  String get loginAccountHint => '请输入工号';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginPasswordHint => '请输入密码';

  @override
  String get loginButton => '登录';

  @override
  String get loginForgotPassword => '忘记密码？';

  @override
  String get loginForgotPasswordTitle => '忘记密码';

  @override
  String get loginForgotPasswordMessage => '请联系调度或管理员重置密码。';

  @override
  String get loginShowPassword => '显示密码';

  @override
  String get loginHidePassword => '隐藏密码';

  @override
  String get loginDemoHint =>
      '演示账号 — 工号：0088001 · 密码：123456（工程师）、工号：0088005 · 密码：123456（工程师）';

  @override
  String get commonClose => '关闭';

  @override
  String get commonLanguage => '语言';

  @override
  String get commonCopy => '复制';

  @override
  String get commonCopied => '已复制';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '维修工单';

  @override
  String homeWelcome(String name) {
    return '欢迎，$name';
  }

  @override
  String get homeLogout => '退出登录';

  @override
  String get homeEmptyTitle => '暂无工单';

  @override
  String get homeEmptySubtitle => '新工单会显示在这里。';

  @override
  String get workOrderTitle => '维修工单';

  @override
  String get workOrderFilterAll => '全部';

  @override
  String get workOrderFilterPending => '待接单';

  @override
  String get workOrderFilterInProgress => '进行中';

  @override
  String get workOrderFilterCompleted => '已完成';

  @override
  String get workOrderStatusPending => '待接单';

  @override
  String get workOrderStatusAccepted => '已接单';

  @override
  String get workOrderStatusEnRoute => '前往中';

  @override
  String get workOrderStatusOnSite => '已到场';

  @override
  String get workOrderStatusRepairing => '维修中';

  @override
  String get workOrderStatusWaitingParts => '待料';

  @override
  String get workOrderStatusAwaitingCustomerConfirm => '待客户确认';

  @override
  String get workOrderStatusCompleted => '已完成';

  @override
  String get workOrderStatusCancelled => '已取消';

  @override
  String get workOrderPriorityUrgent => '急件';

  @override
  String get workOrderEmptyTitle => '暂无工单';

  @override
  String get workOrderEmptySubtitle => '新工单会显示在这里。';

  @override
  String get workOrderErrorTitle => '工单加载失败';

  @override
  String get workOrderRetry => '重试';

  @override
  String get workOrderDetailTitle => '工单详情';

  @override
  String get workOrderJobNo => '工单编号';

  @override
  String get workOrderCustomer => '客户';

  @override
  String get workOrderContact => '联系人';

  @override
  String get workOrderAddress => '地址';

  @override
  String get workOrderSummary => '问题';

  @override
  String get workOrderScheduledAt => '预约时间';

  @override
  String get workOrderStatusLabel => '状态';

  @override
  String get workOrderActionAccept => '接单';

  @override
  String get workOrderActionDepart => '出发';

  @override
  String get workOrderActionArrive => '到场';

  @override
  String get workOrderActionStartRepair => '开始维修';

  @override
  String get workOrderActionWaitForParts => '待料';

  @override
  String get workOrderActionResumeRepair => '继续维修';

  @override
  String get workOrderActionSubmitForConfirm => '提交客户确认';

  @override
  String get workOrderActionCustomerConfirm => '客户确认';

  @override
  String get workOrderActionRework => '返工';

  @override
  String get workOrderActionReassign => '改派';

  @override
  String get workOrderActionCancel => '取消';

  @override
  String get errorIllegalTransition => '当前状态不允许此操作';

  @override
  String get errorAccountRequired => '请输入账号';

  @override
  String get errorPasswordRequired => '请输入密码';

  @override
  String get errorPasswordTooShort => '密码至少 6 位';

  @override
  String get errorInvalidCredentials => '账号或密码错误';

  @override
  String get errorNetwork => '网络错误，请稍后重试';

  @override
  String get errorUnknown => '发生错误，请稍后重试';

  @override
  String get errorValidation => '提交内容有误，请检查后重试';

  @override
  String get errorUnauthenticated => '登录已失效，请重新登录';

  @override
  String get errorForbidden => '没有操作权限';

  @override
  String get errorNotFound => '数据不存在或已被删除';

  @override
  String get errorConflict => '数据已变化，请刷新后重试';

  @override
  String get errorBusinessRule => '当前状态不允许该操作';

  @override
  String get errorTooManyRequests => '操作过于频繁，请稍后再试';

  @override
  String get errorTimeout => '请求超时，请检查网络后重试';

  @override
  String get errorServer => '服务器异常，请稍后重试';

  @override
  String workOrderNewArrived(String jobNo) {
    return '新工单 $jobNo 已送达';
  }

  @override
  String get workOrderTimeline => '状态时间线';

  @override
  String get workOrderTimelineEmpty => '暂无状态变更';

  @override
  String get workOrderServiceType => '维修方式';

  @override
  String get workOrderServiceTypeRemote => '远程维修';

  @override
  String get workOrderServiceTypeOnSite => '现场维修';

  @override
  String get workOrderPhotoTitle => '现场照片';

  @override
  String get workOrderPhotoSceneArrive => '到场';

  @override
  String get workOrderPhotoSceneFault => '故障';

  @override
  String get workOrderPhotoSceneComplete => '完工';

  @override
  String get workOrderPhotoHint => '照片会加上工单号、工号与拍摄时间水印。';

  @override
  String get workOrderPhotoCapture => '拍照';

  @override
  String get workOrderPhotoRetake => '重拍';

  @override
  String get workOrderPhotoUpload => '上传并继续';

  @override
  String get workOrderPhotoCapturing => '处理中…';

  @override
  String get workOrderPhotoCameraDenied => '需要相机权限才能拍照，请在系统设置中允许后重试。';

  @override
  String get workOrderPhotoCameraFailed => '相机启动失败，请重试。';

  @override
  String get workOrderPhotoRenderFailed => '照片处理失败，请重拍。';

  @override
  String get errorPhotoRequired => '请先拍摄对应场景的照片';

  @override
  String get commonRetry => '重试';

  @override
  String get workOrderSearchHint => '搜索工单号、客户或地址';

  @override
  String get workOrderSearchClear => '清除搜索';

  @override
  String get workOrderSearchEmpty => '没有匹配的工单';

  @override
  String get workOrderSelectPrompt => '选择左侧工单查看详情';

  @override
  String get themeSwitchToDark => '切换到深色';

  @override
  String get themeSwitchToLight => '切换到浅色';

  @override
  String get errorAccountInUse => '此工号已在另一台设备登录';

  @override
  String get errorSessionReplaced => '此账号已在其他设备登录';

  @override
  String get loginAccountInUseTitle => '工号已在其他设备登录';

  @override
  String get loginAccountInUseMessage => '继续登录会让另一台设备下线。';

  @override
  String get loginTakeoverConfirm => '继续并让旧设备下线';

  @override
  String get loginTakeoverCancel => '取消';

  @override
  String get workOrderCall => '拨打';

  @override
  String get workOrderCallFailed => '无法打开拨号器';

  @override
  String workOrderDuration(String duration) {
    return '用时 $duration';
  }

  @override
  String workOrderDurationHours(int hours) {
    return '$hours小时';
  }

  @override
  String workOrderDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String workOrderDurationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get workOrderUnassigned => '未指派';

  @override
  String workOrderAssignedBody(String employeeCode, String displayName) {
    return '已指派给你（$employeeCode - $displayName）负责';
  }

  @override
  String get partsTitle => '零件库存';

  @override
  String get partsSearchHint => '搜索零件编号或名称';

  @override
  String get partsEmpty => '暂无零件';

  @override
  String get partsStock => '库存';

  @override
  String get partsClear => '清除搜索';

  @override
  String get partUnitPcs => '个';

  @override
  String get partUnitRoll => '卷';

  @override
  String get partUnitPiece => '件';

  @override
  String get partUnitSet => '套';

  @override
  String get partUnitBox => '盒';

  @override
  String get partUnitMeter => '米';

  @override
  String get partCategoryPrinter => '打印机';

  @override
  String get partCategoryConsumable => '耗材';

  @override
  String get partCategoryAccessory => '配件';

  @override
  String get partCategoryPayment => '支付设备';

  @override
  String get partCategoryPower => '电源';

  @override
  String get partCategoryCable => '线材';

  @override
  String get homeTabWorkOrders => '工单';

  @override
  String get homeTabParts => '零件';

  @override
  String get workOrderPartsTitle => '所需零件';

  @override
  String get workOrderPartsConfirmTitle => '出发前确认携带零件';

  @override
  String get workOrderPartsConfirmHint => '请确认每一项已携带的零件。';

  @override
  String workOrderPartsConfirmPending(int count) {
    return '还需确认 $count 项';
  }

  @override
  String get workOrderPartsConfirmAction => '确认携带并出发';

  @override
  String get workOrderPartsConfirmCancel => '取消';

  @override
  String get workOrderPartsConfirmReady => '已全部确认';

  @override
  String workOrderPartsCount(int count) {
    return '需带 $count 种零件';
  }
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => '維修部工程師登入';

  @override
  String get loginSubtitle => '登入後接收及管理維修工單';

  @override
  String get loginAccountLabel => '工號';

  @override
  String get loginAccountHint => '請輸入工號';

  @override
  String get loginPasswordLabel => '密碼';

  @override
  String get loginPasswordHint => '請輸入密碼';

  @override
  String get loginButton => '登入';

  @override
  String get loginForgotPassword => '忘記密碼？';

  @override
  String get loginForgotPasswordTitle => '忘記密碼';

  @override
  String get loginForgotPasswordMessage => '請聯絡調度或管理員重設密碼。';

  @override
  String get loginShowPassword => '顯示密碼';

  @override
  String get loginHidePassword => '隱藏密碼';

  @override
  String get loginDemoHint =>
      '演示帳號 — 工號：0088001 · 密碼：123456（工程師）、工號：0088005 · 密碼：123456（工程師）';

  @override
  String get commonClose => '關閉';

  @override
  String get commonLanguage => '語言';

  @override
  String get commonCopy => '複製';

  @override
  String get commonCopied => '已複製';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => '維修工單';

  @override
  String homeWelcome(String name) {
    return '歡迎，$name';
  }

  @override
  String get homeLogout => '登出';

  @override
  String get homeEmptyTitle => '暫無工單';

  @override
  String get homeEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get workOrderTitle => '維修工單';

  @override
  String get workOrderFilterAll => '全部';

  @override
  String get workOrderFilterPending => '待接單';

  @override
  String get workOrderFilterInProgress => '進行中';

  @override
  String get workOrderFilterCompleted => '已完成';

  @override
  String get workOrderStatusPending => '待接單';

  @override
  String get workOrderStatusAccepted => '已接單';

  @override
  String get workOrderStatusEnRoute => '前往中';

  @override
  String get workOrderStatusOnSite => '已到場';

  @override
  String get workOrderStatusRepairing => '維修中';

  @override
  String get workOrderStatusWaitingParts => '待料';

  @override
  String get workOrderStatusAwaitingCustomerConfirm => '待客戶確認';

  @override
  String get workOrderStatusCompleted => '已完成';

  @override
  String get workOrderStatusCancelled => '已取消';

  @override
  String get workOrderPriorityUrgent => '急件';

  @override
  String get workOrderEmptyTitle => '暫無工單';

  @override
  String get workOrderEmptySubtitle => '新工單會顯示在這裡。';

  @override
  String get workOrderErrorTitle => '工單載入失敗';

  @override
  String get workOrderRetry => '重試';

  @override
  String get workOrderDetailTitle => '工單詳情';

  @override
  String get workOrderJobNo => '工單編號';

  @override
  String get workOrderCustomer => '客戶';

  @override
  String get workOrderContact => '聯絡人';

  @override
  String get workOrderAddress => '地址';

  @override
  String get workOrderSummary => '問題';

  @override
  String get workOrderScheduledAt => '預約時間';

  @override
  String get workOrderStatusLabel => '狀態';

  @override
  String get workOrderActionAccept => '接單';

  @override
  String get workOrderActionDepart => '出發';

  @override
  String get workOrderActionArrive => '到場';

  @override
  String get workOrderActionStartRepair => '開始維修';

  @override
  String get workOrderActionWaitForParts => '待料';

  @override
  String get workOrderActionResumeRepair => '繼續維修';

  @override
  String get workOrderActionSubmitForConfirm => '提交客戶確認';

  @override
  String get workOrderActionCustomerConfirm => '客戶確認';

  @override
  String get workOrderActionRework => '返工';

  @override
  String get workOrderActionReassign => '改派';

  @override
  String get workOrderActionCancel => '取消';

  @override
  String get errorIllegalTransition => '目前狀態不允許此操作';

  @override
  String get errorAccountRequired => '請輸入帳號';

  @override
  String get errorPasswordRequired => '請輸入密碼';

  @override
  String get errorPasswordTooShort => '密碼至少 6 位';

  @override
  String get errorInvalidCredentials => '帳號或密碼錯誤';

  @override
  String get errorNetwork => '網路錯誤，請稍後再試';

  @override
  String get errorUnknown => '發生錯誤，請稍後再試';

  @override
  String get errorValidation => '提交內容有誤，請檢查後重試';

  @override
  String get errorUnauthenticated => '登入已失效，請重新登入';

  @override
  String get errorForbidden => '沒有操作權限';

  @override
  String get errorNotFound => '資料不存在或已被刪除';

  @override
  String get errorConflict => '資料已變更，請重新整理後重試';

  @override
  String get errorBusinessRule => '目前狀態不允許此操作';

  @override
  String get errorTooManyRequests => '操作過於頻繁，請稍後再試';

  @override
  String get errorTimeout => '請求逾時，請檢查網路後重試';

  @override
  String get errorServer => '伺服器異常，請稍後重試';

  @override
  String workOrderNewArrived(String jobNo) {
    return '新工單 $jobNo 已送達';
  }

  @override
  String get workOrderTimeline => '狀態時間線';

  @override
  String get workOrderTimelineEmpty => '暫無狀態變更';

  @override
  String get workOrderServiceType => '維修方式';

  @override
  String get workOrderServiceTypeRemote => '遠端維修';

  @override
  String get workOrderServiceTypeOnSite => '現場維修';

  @override
  String get workOrderPhotoTitle => '現場照片';

  @override
  String get workOrderPhotoSceneArrive => '到場';

  @override
  String get workOrderPhotoSceneFault => '故障';

  @override
  String get workOrderPhotoSceneComplete => '完工';

  @override
  String get workOrderPhotoHint => '照片會加上工單號、工號與拍攝時間水印。';

  @override
  String get workOrderPhotoCapture => '拍照';

  @override
  String get workOrderPhotoRetake => '重拍';

  @override
  String get workOrderPhotoUpload => '上傳並繼續';

  @override
  String get workOrderPhotoCapturing => '處理中…';

  @override
  String get workOrderPhotoCameraDenied => '需要相機權限才能拍照，請在系統設定中允許後重試。';

  @override
  String get workOrderPhotoCameraFailed => '相機啟動失敗，請重試。';

  @override
  String get workOrderPhotoRenderFailed => '照片處理失敗，請重拍。';

  @override
  String get errorPhotoRequired => '請先拍攝對應場景的照片';

  @override
  String get commonRetry => '重試';

  @override
  String get workOrderSearchHint => '搜尋工單號、客戶或地址';

  @override
  String get workOrderSearchClear => '清除搜尋';

  @override
  String get workOrderSearchEmpty => '沒有符合的工單';

  @override
  String get workOrderSelectPrompt => '選擇左側工單查看詳情';

  @override
  String get themeSwitchToDark => '切換到深色';

  @override
  String get themeSwitchToLight => '切換到淺色';

  @override
  String get errorAccountInUse => '此工號已在另一台裝置登入';

  @override
  String get errorSessionReplaced => '此帳號已在其他裝置登入';

  @override
  String get loginAccountInUseTitle => '工號已在其他裝置登入';

  @override
  String get loginAccountInUseMessage => '繼續登入會讓另一台裝置下線。';

  @override
  String get loginTakeoverConfirm => '繼續並讓舊裝置下線';

  @override
  String get loginTakeoverCancel => '取消';

  @override
  String get workOrderCall => '撥打';

  @override
  String get workOrderCallFailed => '無法開啟撥號程式';

  @override
  String workOrderDuration(String duration) {
    return '用時 $duration';
  }

  @override
  String workOrderDurationHours(int hours) {
    return '$hours小時';
  }

  @override
  String workOrderDurationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String workOrderDurationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get workOrderUnassigned => '未指派';

  @override
  String workOrderAssignedBody(String employeeCode, String displayName) {
    return '已指派給你（$employeeCode - $displayName）負責';
  }

  @override
  String get partsTitle => '零件庫存';

  @override
  String get partsSearchHint => '搜尋零件編號或名稱';

  @override
  String get partsEmpty => '暫無零件';

  @override
  String get partsStock => '庫存';

  @override
  String get partsClear => '清除搜尋';

  @override
  String get partUnitPcs => '個';

  @override
  String get partUnitRoll => '捲';

  @override
  String get partUnitPiece => '件';

  @override
  String get partUnitSet => '套';

  @override
  String get partUnitBox => '盒';

  @override
  String get partUnitMeter => '公尺';

  @override
  String get partCategoryPrinter => '打印機';

  @override
  String get partCategoryConsumable => '耗材';

  @override
  String get partCategoryAccessory => '配件';

  @override
  String get partCategoryPayment => '支付設備';

  @override
  String get partCategoryPower => '電源';

  @override
  String get partCategoryCable => '線材';

  @override
  String get homeTabWorkOrders => '工單';

  @override
  String get homeTabParts => '零件';

  @override
  String get workOrderPartsTitle => '所需零件';

  @override
  String get workOrderPartsConfirmTitle => '出發前確認攜帶零件';

  @override
  String get workOrderPartsConfirmHint => '請確認每一項已攜帶的零件。';

  @override
  String workOrderPartsConfirmPending(int count) {
    return '還需確認 $count 項';
  }

  @override
  String get workOrderPartsConfirmAction => '確認攜帶並出發';

  @override
  String get workOrderPartsConfirmCancel => '取消';

  @override
  String get workOrderPartsConfirmReady => '已全部確認';

  @override
  String workOrderPartsCount(int count) {
    return '需帶 $count 種零件';
  }
}
