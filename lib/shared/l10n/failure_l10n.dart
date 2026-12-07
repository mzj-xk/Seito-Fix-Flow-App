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
        FailureCode.network => l10n.errorNetwork,
        FailureCode.unknown => l10n.errorUnknown,
      };
}
