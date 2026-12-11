// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Seito Fix Flow';

  @override
  String get loginTitle => 'Service Engineer Sign In';

  @override
  String get loginSubtitle => 'Sign in to receive and manage work orders';

  @override
  String get loginAccountLabel => 'Employee code';

  @override
  String get loginAccountHint => 'Enter your employee code';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginPasswordHint => 'Enter your password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginForgotPasswordTitle => 'Forgot password';

  @override
  String get loginForgotPasswordMessage =>
      'Please contact your dispatcher or administrator to reset your password.';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginDemoHint =>
      'Demo accounts — Employee code: 0088001 · Password: 123456 (engineer), Employee code: 0088005 · Password: 123456 (engineer)';

  @override
  String get commonClose => 'Close';

  @override
  String get commonLanguage => 'Language';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get homeTitle => 'Work Orders';

  @override
  String homeWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeLogout => 'Sign out';

  @override
  String get homeEmptyTitle => 'No work orders yet';

  @override
  String get homeEmptySubtitle => 'New work orders will appear here.';

  @override
  String get workOrderTitle => 'Work Orders';

  @override
  String get workOrderFilterAll => 'All';

  @override
  String get workOrderFilterPending => 'Pending';

  @override
  String get workOrderFilterInProgress => 'In progress';

  @override
  String get workOrderFilterCompleted => 'Completed';

  @override
  String get workOrderStatusPending => 'Pending';

  @override
  String get workOrderStatusAccepted => 'Accepted';

  @override
  String get workOrderStatusEnRoute => 'On the way';

  @override
  String get workOrderStatusOnSite => 'On site';

  @override
  String get workOrderStatusRepairing => 'Repairing';

  @override
  String get workOrderStatusWaitingParts => 'Waiting for parts';

  @override
  String get workOrderStatusAwaitingCustomerConfirm => 'Awaiting confirmation';

  @override
  String get workOrderStatusCompleted => 'Completed';

  @override
  String get workOrderStatusCancelled => 'Cancelled';

  @override
  String get workOrderPriorityUrgent => 'Urgent';

  @override
  String get workOrderEmptyTitle => 'No work orders';

  @override
  String get workOrderEmptySubtitle => 'New work orders will appear here.';

  @override
  String get workOrderErrorTitle => 'Failed to load work orders';

  @override
  String get workOrderRetry => 'Retry';

  @override
  String get workOrderDetailTitle => 'Work Order';

  @override
  String get workOrderJobNo => 'Job No.';

  @override
  String get workOrderCustomer => 'Customer';

  @override
  String get workOrderContact => 'Contact';

  @override
  String get workOrderAddress => 'Address';

  @override
  String get workOrderSummary => 'Issue';

  @override
  String get workOrderScheduledAt => 'Scheduled';

  @override
  String get workOrderStatusLabel => 'Status';

  @override
  String get workOrderActionAccept => 'Accept';

  @override
  String get workOrderActionDepart => 'Depart';

  @override
  String get workOrderActionArrive => 'Arrive';

  @override
  String get workOrderActionStartRepair => 'Start repair';

  @override
  String get workOrderActionWaitForParts => 'Waiting for parts';

  @override
  String get workOrderActionResumeRepair => 'Resume repair';

  @override
  String get workOrderActionSubmitForConfirm => 'Submit for confirmation';

  @override
  String get workOrderActionCustomerConfirm => 'Customer confirmed';

  @override
  String get workOrderActionRework => 'Rework';

  @override
  String get workOrderActionReassign => 'Reassign';

  @override
  String get workOrderActionCancel => 'Cancel';

  @override
  String get errorIllegalTransition =>
      'This action is not allowed for the current status.';

  @override
  String get errorAccountRequired => 'Please enter your account';

  @override
  String get errorPasswordRequired => 'Please enter your password';

  @override
  String get errorPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get errorInvalidCredentials => 'Incorrect account or password';

  @override
  String get errorNetwork => 'Network error, please try again';

  @override
  String get errorUnknown => 'Something went wrong, please try again';

  @override
  String get errorValidation =>
      'Some fields are invalid. Please check and try again.';

  @override
  String get errorUnauthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You do not have permission for this action.';

  @override
  String get errorNotFound => 'The item no longer exists.';

  @override
  String get errorConflict =>
      'The data has changed. Please refresh and try again.';

  @override
  String get errorBusinessRule =>
      'This action is not allowed in the current state.';

  @override
  String get errorTooManyRequests =>
      'Too many requests. Please try again later.';

  @override
  String get errorTimeout =>
      'Request timed out. Check your network and try again.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String workOrderNewArrived(String jobNo) {
    return 'New work order $jobNo has arrived';
  }

  @override
  String get workOrderTimeline => 'Status timeline';

  @override
  String get workOrderTimelineEmpty => 'No status changes yet';

  @override
  String get workOrderServiceType => 'Service type';

  @override
  String get workOrderServiceTypeRemote => 'Remote';

  @override
  String get workOrderServiceTypeOnSite => 'On-site';

  @override
  String get workOrderPhotoTitle => 'On-site photo';

  @override
  String get workOrderPhotoSceneArrive => 'Arrival';

  @override
  String get workOrderPhotoSceneFault => 'Fault';

  @override
  String get workOrderPhotoSceneComplete => 'Completion';

  @override
  String get workOrderPhotoHint =>
      'The photo is watermarked with the job number, employee code and capture time.';

  @override
  String get workOrderPhotoCapture => 'Take photo';

  @override
  String get workOrderPhotoRetake => 'Retake';

  @override
  String get workOrderPhotoUpload => 'Upload and continue';

  @override
  String get workOrderPhotoCapturing => 'Processing…';

  @override
  String get workOrderPhotoCameraDenied =>
      'Camera permission is required. Allow it in system settings and retry.';

  @override
  String get workOrderPhotoCameraFailed =>
      'Camera could not start. Please retry.';

  @override
  String get workOrderPhotoRenderFailed =>
      'Could not process the photo. Please retake it.';

  @override
  String get errorPhotoRequired => 'Take the required photo before continuing';

  @override
  String get commonRetry => 'Retry';

  @override
  String get workOrderSearchHint => 'Search job no, customer or address';

  @override
  String get workOrderSearchClear => 'Clear search';

  @override
  String get workOrderSearchEmpty => 'No matching work orders';

  @override
  String get workOrderSelectPrompt => 'Select a work order to view details';

  @override
  String get themeSwitchToDark => 'Switch to dark';

  @override
  String get themeSwitchToLight => 'Switch to light';

  @override
  String get errorAccountInUse =>
      'This employee code is already active on another device.';

  @override
  String get errorSessionReplaced =>
      'This account was signed in on another device.';

  @override
  String get loginAccountInUseTitle => 'Employee code already signed in';

  @override
  String get loginAccountInUseMessage =>
      'Continuing will sign out the other device.';

  @override
  String get loginTakeoverConfirm => 'Continue and sign out the other device';

  @override
  String get loginTakeoverCancel => 'Cancel';

  @override
  String get workOrderCall => 'Call';

  @override
  String get workOrderCallFailed => 'Unable to open the dialer';

  @override
  String workOrderDuration(String duration) {
    return 'Duration $duration';
  }

  @override
  String workOrderDurationHours(int hours) {
    return '${hours}h';
  }

  @override
  String workOrderDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String workOrderDurationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get workOrderUnassigned => 'Unassigned';

  @override
  String workOrderAssignedBody(String employeeCode, String displayName) {
    return 'Assigned to you ($employeeCode - $displayName)';
  }

  @override
  String get partsTitle => 'Parts inventory';

  @override
  String get partsSearchHint => 'Search part number or name';

  @override
  String get partsEmpty => 'No parts found';

  @override
  String get partsStock => 'Stock';

  @override
  String get partsClear => 'Clear search';

  @override
  String get partUnitPcs => 'pcs';

  @override
  String get partUnitRoll => 'rolls';

  @override
  String get partUnitPiece => 'pcs';

  @override
  String get partUnitSet => 'sets';

  @override
  String get partUnitBox => 'boxes';

  @override
  String get partUnitMeter => 'm';

  @override
  String get partCategoryPrinter => 'Printer';

  @override
  String get partCategoryConsumable => 'Consumable';

  @override
  String get partCategoryAccessory => 'Accessory';

  @override
  String get partCategoryPayment => 'Payment';

  @override
  String get partCategoryPower => 'Power';

  @override
  String get partCategoryCable => 'Cable';

  @override
  String get homeTabWorkOrders => 'Work orders';

  @override
  String get homeTabParts => 'Parts';

  @override
  String get workOrderPartsTitle => 'Required parts';

  @override
  String get workOrderPartsConfirmTitle => 'Confirm parts before departure';

  @override
  String get workOrderPartsConfirmHint => 'Check every part you are carrying.';

  @override
  String workOrderPartsConfirmPending(int count) {
    return '$count item(s) still unchecked';
  }

  @override
  String get workOrderPartsConfirmAction => 'Confirm and depart';

  @override
  String get workOrderPartsConfirmCancel => 'Cancel';

  @override
  String get workOrderPartsConfirmReady => 'All parts confirmed';

  @override
  String workOrderPartsCount(int count) {
    return '$count part(s) to carry';
  }
}
