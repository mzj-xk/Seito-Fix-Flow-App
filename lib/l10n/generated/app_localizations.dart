import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale('zh', 'CN'),
    Locale('zh', 'TW'),
  ];

  /// Application name
  ///
  /// In en, this message translates to:
  /// **'Seito Fix Flow'**
  String get appName;

  /// Login page title
  ///
  /// In en, this message translates to:
  /// **'Service Engineer Sign In'**
  String get loginTitle;

  /// Login page subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to receive and manage work orders'**
  String get loginSubtitle;

  /// Account field label
  ///
  /// In en, this message translates to:
  /// **'Employee code'**
  String get loginAccountLabel;

  /// Account field placeholder
  ///
  /// In en, this message translates to:
  /// **'Enter your employee code'**
  String get loginAccountHint;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// Password field placeholder
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordHint;

  /// Login submit button
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// Forgot password action
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// Forgot password dialog title
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get loginForgotPasswordTitle;

  /// Forgot password dialog body
  ///
  /// In en, this message translates to:
  /// **'Please contact your dispatcher or administrator to reset your password.'**
  String get loginForgotPasswordMessage;

  /// Password visibility toggle, show state
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// Password visibility toggle, hide state
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// Demo credentials hint, remove before production
  ///
  /// In en, this message translates to:
  /// **'Demo accounts — Employee code: 0088001 · Password: 123456 (engineer), Employee code: 0088005 · Password: 123456 (engineer)'**
  String get loginDemoHint;

  /// Generic close action
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Language switcher tooltip
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get commonLanguage;

  /// Copy action
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// Copy success message
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get commonCopied;

  /// Language name: English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language name: Traditional Chinese
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageTraditionalChinese;

  /// Language name: Simplified Chinese
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageSimplifiedChinese;

  /// Home page title
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get homeTitle;

  /// Home page welcome message
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String homeWelcome(String name);

  /// Sign out action
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get homeLogout;

  /// Home empty state title
  ///
  /// In en, this message translates to:
  /// **'No work orders yet'**
  String get homeEmptyTitle;

  /// Home empty state subtitle
  ///
  /// In en, this message translates to:
  /// **'New work orders will appear here.'**
  String get homeEmptySubtitle;

  /// Work order list title
  ///
  /// In en, this message translates to:
  /// **'Work Orders'**
  String get workOrderTitle;

  /// Work order filter: all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get workOrderFilterAll;

  /// Work order filter: pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get workOrderFilterPending;

  /// Work order filter: in progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get workOrderFilterInProgress;

  /// Work order filter: completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workOrderFilterCompleted;

  /// Work order status: pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get workOrderStatusPending;

  /// Work order status: accepted
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get workOrderStatusAccepted;

  /// Work order status: en route
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get workOrderStatusEnRoute;

  /// Work order status: on site
  ///
  /// In en, this message translates to:
  /// **'On site'**
  String get workOrderStatusOnSite;

  /// Work order status: repairing
  ///
  /// In en, this message translates to:
  /// **'Repairing'**
  String get workOrderStatusRepairing;

  /// Work order status: waiting for parts
  ///
  /// In en, this message translates to:
  /// **'Waiting for parts'**
  String get workOrderStatusWaitingParts;

  /// Work order status: awaiting customer confirmation
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get workOrderStatusAwaitingCustomerConfirm;

  /// Work order status: completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workOrderStatusCompleted;

  /// Work order status: cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get workOrderStatusCancelled;

  /// Work order priority: urgent
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get workOrderPriorityUrgent;

  /// Work order list empty title
  ///
  /// In en, this message translates to:
  /// **'No work orders'**
  String get workOrderEmptyTitle;

  /// Work order list empty subtitle
  ///
  /// In en, this message translates to:
  /// **'New work orders will appear here.'**
  String get workOrderEmptySubtitle;

  /// Work order list error title
  ///
  /// In en, this message translates to:
  /// **'Failed to load work orders'**
  String get workOrderErrorTitle;

  /// Retry action
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get workOrderRetry;

  /// Work order detail title
  ///
  /// In en, this message translates to:
  /// **'Work Order'**
  String get workOrderDetailTitle;

  /// Job number label
  ///
  /// In en, this message translates to:
  /// **'Job No.'**
  String get workOrderJobNo;

  /// Customer label
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get workOrderCustomer;

  /// Customer contact label
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get workOrderContact;

  /// Address label
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get workOrderAddress;

  /// Issue summary label
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get workOrderSummary;

  /// Scheduled time label
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get workOrderScheduledAt;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get workOrderStatusLabel;

  /// Work order action: accept
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get workOrderActionAccept;

  /// Work order action: depart
  ///
  /// In en, this message translates to:
  /// **'Depart'**
  String get workOrderActionDepart;

  /// Work order action: arrive
  ///
  /// In en, this message translates to:
  /// **'Arrive'**
  String get workOrderActionArrive;

  /// Work order action: start repair
  ///
  /// In en, this message translates to:
  /// **'Start repair'**
  String get workOrderActionStartRepair;

  /// Work order action: wait for parts
  ///
  /// In en, this message translates to:
  /// **'Waiting for parts'**
  String get workOrderActionWaitForParts;

  /// Work order action: resume repair
  ///
  /// In en, this message translates to:
  /// **'Resume repair'**
  String get workOrderActionResumeRepair;

  /// Work order action: submit for confirmation
  ///
  /// In en, this message translates to:
  /// **'Submit for confirmation'**
  String get workOrderActionSubmitForConfirm;

  /// Work order action: customer confirmed
  ///
  /// In en, this message translates to:
  /// **'Customer confirmed'**
  String get workOrderActionCustomerConfirm;

  /// Work order action: rework
  ///
  /// In en, this message translates to:
  /// **'Rework'**
  String get workOrderActionRework;

  /// Work order action: reassign
  ///
  /// In en, this message translates to:
  /// **'Reassign'**
  String get workOrderActionReassign;

  /// Work order action: cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get workOrderActionCancel;

  /// Illegal work order transition
  ///
  /// In en, this message translates to:
  /// **'This action is not allowed for the current status.'**
  String get errorIllegalTransition;

  /// Validation: account is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your account'**
  String get errorAccountRequired;

  /// Validation: password is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get errorPasswordRequired;

  /// Validation: password too short
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get errorPasswordTooShort;

  /// Login failed: wrong credentials
  ///
  /// In en, this message translates to:
  /// **'Incorrect account or password'**
  String get errorInvalidCredentials;

  /// Network failure
  ///
  /// In en, this message translates to:
  /// **'Network error, please try again'**
  String get errorNetwork;

  /// Unknown failure
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again'**
  String get errorUnknown;

  /// 400001 validation failed
  ///
  /// In en, this message translates to:
  /// **'Some fields are invalid. Please check and try again.'**
  String get errorValidation;

  /// 401 session invalid
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthenticated;

  /// 403 forbidden
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action.'**
  String get errorForbidden;

  /// 404 not found
  ///
  /// In en, this message translates to:
  /// **'The item no longer exists.'**
  String get errorNotFound;

  /// 409 conflict / duplicate
  ///
  /// In en, this message translates to:
  /// **'The data has changed. Please refresh and try again.'**
  String get errorConflict;

  /// 422 business rule
  ///
  /// In en, this message translates to:
  /// **'This action is not allowed in the current state.'**
  String get errorBusinessRule;

  /// 429 rate limited
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later.'**
  String get errorTooManyRequests;

  /// local timeout
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Check your network and try again.'**
  String get errorTimeout;

  /// 5xx server error
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get errorServer;

  /// Snackbar shown when a new work order arrives over the websocket
  ///
  /// In en, this message translates to:
  /// **'New work order {jobNo} has arrived'**
  String workOrderNewArrived(String jobNo);

  /// Work order detail: status history section title
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get workOrderTimeline;

  /// Work order detail: empty status history
  ///
  /// In en, this message translates to:
  /// **'No status changes yet'**
  String get workOrderTimelineEmpty;

  /// Work order detail: service type label
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get workOrderServiceType;

  /// Service type: remote repair
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get workOrderServiceTypeRemote;

  /// Service type: on-site repair
  ///
  /// In en, this message translates to:
  /// **'On-site'**
  String get workOrderServiceTypeOnSite;

  /// No description provided for @workOrderPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'On-site photo'**
  String get workOrderPhotoTitle;

  /// No description provided for @workOrderPhotoSceneArrive.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get workOrderPhotoSceneArrive;

  /// No description provided for @workOrderPhotoSceneFault.
  ///
  /// In en, this message translates to:
  /// **'Fault'**
  String get workOrderPhotoSceneFault;

  /// No description provided for @workOrderPhotoSceneComplete.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get workOrderPhotoSceneComplete;

  /// No description provided for @workOrderPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'The photo is watermarked with the job number, employee code and capture time.'**
  String get workOrderPhotoHint;

  /// No description provided for @workOrderPhotoCapture.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get workOrderPhotoCapture;

  /// No description provided for @workOrderPhotoRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get workOrderPhotoRetake;

  /// No description provided for @workOrderPhotoUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload and continue'**
  String get workOrderPhotoUpload;

  /// No description provided for @workOrderPhotoCapturing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get workOrderPhotoCapturing;

  /// No description provided for @workOrderPhotoCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required. Allow it in system settings and retry.'**
  String get workOrderPhotoCameraDenied;

  /// No description provided for @workOrderPhotoCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Camera could not start. Please retry.'**
  String get workOrderPhotoCameraFailed;

  /// No description provided for @workOrderPhotoRenderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not process the photo. Please retake it.'**
  String get workOrderPhotoRenderFailed;

  /// No description provided for @errorPhotoRequired.
  ///
  /// In en, this message translates to:
  /// **'Take the required photo before continuing'**
  String get errorPhotoRequired;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @workOrderSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search job no, customer or address'**
  String get workOrderSearchHint;

  /// No description provided for @workOrderSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get workOrderSearchClear;

  /// No description provided for @workOrderSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching work orders'**
  String get workOrderSearchEmpty;

  /// No description provided for @workOrderSelectPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a work order to view details'**
  String get workOrderSelectPrompt;

  /// No description provided for @themeSwitchToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark'**
  String get themeSwitchToDark;

  /// No description provided for @themeSwitchToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light'**
  String get themeSwitchToLight;

  /// No description provided for @errorAccountInUse.
  ///
  /// In en, this message translates to:
  /// **'This employee code is already active on another device.'**
  String get errorAccountInUse;

  /// No description provided for @errorSessionReplaced.
  ///
  /// In en, this message translates to:
  /// **'This account was signed in on another device.'**
  String get errorSessionReplaced;

  /// No description provided for @loginAccountInUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Employee code already signed in'**
  String get loginAccountInUseTitle;

  /// No description provided for @loginAccountInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'Continuing will sign out the other device.'**
  String get loginAccountInUseMessage;

  /// No description provided for @loginTakeoverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue and sign out the other device'**
  String get loginTakeoverConfirm;

  /// No description provided for @loginTakeoverCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get loginTakeoverCancel;

  /// No description provided for @workOrderCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get workOrderCall;

  /// No description provided for @workOrderCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to open the dialer'**
  String get workOrderCallFailed;

  /// No description provided for @workOrderDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration {duration}'**
  String workOrderDuration(String duration);

  /// No description provided for @workOrderDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h'**
  String workOrderDurationHours(int hours);

  /// No description provided for @workOrderDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String workOrderDurationMinutes(int minutes);

  /// No description provided for @workOrderDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String workOrderDurationSeconds(int seconds);

  /// No description provided for @workOrderUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get workOrderUnassigned;

  /// No description provided for @workOrderAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'Assigned to you ({employeeCode} - {displayName})'**
  String workOrderAssignedBody(String employeeCode, String displayName);

  /// No description provided for @partsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts inventory'**
  String get partsTitle;

  /// No description provided for @partsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search part number or name'**
  String get partsSearchHint;

  /// No description provided for @partsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No parts found'**
  String get partsEmpty;

  /// No description provided for @partsStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get partsStock;

  /// No description provided for @partsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get partsClear;

  /// No description provided for @partUnitPcs.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get partUnitPcs;

  /// No description provided for @partUnitRoll.
  ///
  /// In en, this message translates to:
  /// **'rolls'**
  String get partUnitRoll;

  /// No description provided for @partUnitPiece.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get partUnitPiece;

  /// No description provided for @partUnitSet.
  ///
  /// In en, this message translates to:
  /// **'sets'**
  String get partUnitSet;

  /// No description provided for @partUnitBox.
  ///
  /// In en, this message translates to:
  /// **'boxes'**
  String get partUnitBox;

  /// No description provided for @partUnitMeter.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get partUnitMeter;

  /// No description provided for @partCategoryPrinter.
  ///
  /// In en, this message translates to:
  /// **'Printer'**
  String get partCategoryPrinter;

  /// No description provided for @partCategoryConsumable.
  ///
  /// In en, this message translates to:
  /// **'Consumable'**
  String get partCategoryConsumable;

  /// No description provided for @partCategoryAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get partCategoryAccessory;

  /// No description provided for @partCategoryPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get partCategoryPayment;

  /// No description provided for @partCategoryPower.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get partCategoryPower;

  /// No description provided for @partCategoryCable.
  ///
  /// In en, this message translates to:
  /// **'Cable'**
  String get partCategoryCable;

  /// No description provided for @homeTabWorkOrders.
  ///
  /// In en, this message translates to:
  /// **'Work orders'**
  String get homeTabWorkOrders;

  /// No description provided for @homeTabParts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get homeTabParts;

  /// No description provided for @workOrderPartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Required parts'**
  String get workOrderPartsTitle;

  /// No description provided for @workOrderPartsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm parts before departure'**
  String get workOrderPartsConfirmTitle;

  /// No description provided for @workOrderPartsConfirmHint.
  ///
  /// In en, this message translates to:
  /// **'Check every part you are carrying.'**
  String get workOrderPartsConfirmHint;

  /// No description provided for @workOrderPartsConfirmPending.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s) still unchecked'**
  String workOrderPartsConfirmPending(int count);

  /// No description provided for @workOrderPartsConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm and depart'**
  String get workOrderPartsConfirmAction;

  /// No description provided for @workOrderPartsConfirmCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get workOrderPartsConfirmCancel;

  /// No description provided for @workOrderPartsConfirmReady.
  ///
  /// In en, this message translates to:
  /// **'All parts confirmed'**
  String get workOrderPartsConfirmReady;

  /// No description provided for @workOrderPartsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} part(s) to carry'**
  String workOrderPartsCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
