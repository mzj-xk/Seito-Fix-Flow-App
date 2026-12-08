import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_error_codes.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';

void main() {
  group('isSuccessCode', () {
    test('accepts 2xx business codes', () {
      expect(isSuccessCode(200000), isTrue);
      expect(isSuccessCode(201000), isTrue);
      expect(isSuccessCode(299999), isTrue);
    });

    test('rejects everything else', () {
      expect(isSuccessCode(199999), isFalse);
      expect(isSuccessCode(300000), isFalse);
      expect(isSuccessCode(401001), isFalse);
    });
  });

  group('failureCodeForApiCode', () {
    test('maps documented codes', () {
      expect(failureCodeForApiCode(400001), FailureCode.validation);
      expect(failureCodeForApiCode(401001), FailureCode.invalidCredentials);
      expect(failureCodeForApiCode(401002), FailureCode.unauthenticated);
      expect(failureCodeForApiCode(401003), FailureCode.unauthenticated);
      expect(failureCodeForApiCode(401004), FailureCode.unauthenticated);
      expect(failureCodeForApiCode(403001), FailureCode.forbidden);
      expect(failureCodeForApiCode(404001), FailureCode.notFound);
      expect(failureCodeForApiCode(409002), FailureCode.conflict);
      expect(failureCodeForApiCode(409003), FailureCode.conflict);
      expect(failureCodeForApiCode(422001), FailureCode.businessRule);
      expect(failureCodeForApiCode(429001), FailureCode.tooManyRequests);
      expect(failureCodeForApiCode(500001), FailureCode.server);
      expect(failureCodeForApiCode(503001), FailureCode.server);
    });

    test('unknown and null codes fall back safely', () {
      expect(failureCodeForApiCode(418001), FailureCode.unknown);
      expect(failureCodeForApiCode(123456), FailureCode.unknown);
      expect(failureCodeForApiCode(null), FailureCode.unknown);
    });
  });

  group('ApiException', () {
    test('business code drives the failure code', () {
      const error = ApiException(
        kind: ApiErrorKind.business,
        message: 'Incorrect employee code or password',
        code: 401001,
      );

      expect(error.failureCode, FailureCode.invalidCredentials);
      expect(error.isLocalNetwork, isFalse);
      expect(error.isServer, isFalse);
    });

    test('network and timeout are local-side problems', () {
      const network = ApiException(kind: ApiErrorKind.network, message: 'down');
      const timeout = ApiException(kind: ApiErrorKind.timeout, message: 'slow');

      expect(network.failureCode, FailureCode.network);
      expect(network.isLocalNetwork, isTrue);
      expect(timeout.failureCode, FailureCode.timeout);
      expect(timeout.isLocalNetwork, isTrue);
    });

    test('server errors stay distinct from local errors', () {
      const server = ApiException(
        kind: ApiErrorKind.server,
        message: 'boom',
        code: 500001,
        httpStatus: 500,
      );

      expect(server.failureCode, FailureCode.server);
      expect(server.isServer, isTrue);
      expect(server.isLocalNetwork, isFalse);
    });

    test('unknown kind still produces a safe failure code', () {
      const error = ApiException(
        kind: ApiErrorKind.unknown,
        message: 'odd',
        code: 777777,
      );

      expect(error.failureCode, FailureCode.unknown);
    });
  });
}
