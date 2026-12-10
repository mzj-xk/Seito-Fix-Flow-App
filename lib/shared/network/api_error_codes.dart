import 'package:seito_fix_flow/shared/error/failure.dart';

/// 6-digit business codes: HTTP status (3) + sequence (3).
/// Codes are contract, never renumber them.
abstract final class ApiErrorCode {
  static const success = 200000;
  static const created = 201000;

  static const validationError = 400001;
  static const malformedBody = 400002;
  static const invalidQuery = 400003;

  static const invalidCredentials = 401001;
  static const unauthenticated = 401002;
  static const tokenExpired = 401003;
  static const tokenInvalid = 401004;
  static const sessionReplaced = 401005;

  static const forbidden = 403001;

  static const workOrderNotFound = 404001;
  static const userNotFound = 404002;
  static const routeNotFound = 404003;

  static const jobNoConflict = 409001;
  static const illegalTransition = 409002;
  static const duplicateRequest = 409003;
  static const accountInUse = 409004;

  static const businessRuleViolation = 422001;
  static const customerSuspended = 422002;
  static const photoRequired = 422003;
  static const tooManyRequests = 429001;

  static const internalError = 500001;
  static const databaseError = 500002;
  static const serviceUnavailable = 503001;
}

/// `200000 <= code < 300000` means success.
bool isSuccessCode(int code) => code >= 200000 && code < 300000;

/// Maps a business code to a UI failure. **Unknown codes fall back to
/// [FailureCode.unknown]** so a new backend code never crashes the app.
FailureCode failureCodeForApiCode(int? code) => switch (code) {
      ApiErrorCode.validationError ||
      ApiErrorCode.malformedBody ||
      ApiErrorCode.invalidQuery =>
        FailureCode.validation,
      ApiErrorCode.invalidCredentials => FailureCode.invalidCredentials,
      ApiErrorCode.sessionReplaced => FailureCode.sessionReplaced,
      ApiErrorCode.accountInUse => FailureCode.accountInUse,
      ApiErrorCode.unauthenticated ||
      ApiErrorCode.tokenExpired ||
      ApiErrorCode.tokenInvalid =>
        FailureCode.unauthenticated,
      ApiErrorCode.forbidden => FailureCode.forbidden,
      ApiErrorCode.workOrderNotFound ||
      ApiErrorCode.userNotFound ||
      ApiErrorCode.routeNotFound =>
        FailureCode.notFound,
      ApiErrorCode.jobNoConflict ||
      ApiErrorCode.illegalTransition ||
      ApiErrorCode.duplicateRequest =>
        FailureCode.conflict,
      ApiErrorCode.businessRuleViolation => FailureCode.businessRule,
      ApiErrorCode.photoRequired => FailureCode.photoRequired,
      ApiErrorCode.tooManyRequests => FailureCode.tooManyRequests,
      ApiErrorCode.internalError ||
      ApiErrorCode.databaseError ||
      ApiErrorCode.serviceUnavailable =>
        FailureCode.server,
      _ => FailureCode.unknown,
    };
