import 'package:flutter/widgets.dart';
import 'package:seito_fix_flow/l10n/l10n.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

extension FailureL10n on BuildContext {
  String messageFor(FailureCode code) => switch (code) {
        FailureCode.accountRequired => l10n.errorAccountRequired,
        FailureCode.passwordRequired => l10n.errorPasswordRequired,
        FailureCode.passwordTooShort => l10n.errorPasswordTooShort,
        FailureCode.invalidCredentials => l10n.errorInvalidCredentials,
        FailureCode.illegalTransition => l10n.errorIllegalTransition,
        FailureCode.accountInUse => l10n.errorAccountInUse,
        FailureCode.sessionReplaced => l10n.errorSessionReplaced,
        FailureCode.validation => l10n.errorValidation,
        FailureCode.unauthenticated => l10n.errorUnauthenticated,
        FailureCode.forbidden => l10n.errorForbidden,
        FailureCode.notFound => l10n.errorNotFound,
        FailureCode.conflict => l10n.errorConflict,
        FailureCode.businessRule => l10n.errorBusinessRule,
        FailureCode.photoRequired => l10n.errorPhotoRequired,
        FailureCode.tooManyRequests => l10n.errorTooManyRequests,
        FailureCode.network => l10n.errorNetwork,
        FailureCode.timeout => l10n.errorTimeout,
        FailureCode.server => l10n.errorServer,
        FailureCode.unknown => l10n.errorUnknown,
      };
}
