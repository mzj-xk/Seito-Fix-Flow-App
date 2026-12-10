import 'package:seito_fix_flow/features/auth/data/dto/user_dto.dart';
import 'package:seito_fix_flow/features/auth/domain/failures/auth_exception.dart';
import 'package:seito_fix_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:seito_fix_flow/shared/auth/session_store.dart';
import 'package:seito_fix_flow/shared/entities/user.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({
    required ApiClient api,
    required SessionStore sessionStore,
  })  : _api = api,
        _session = sessionStore;

  final ApiClient _api;
  final SessionStore _session;

  @override
  Future<User> login({
    required String account,
    required String password,
    bool takeover = false,
  }) async {
    try {
      final deviceId = await _session.readDeviceId();
      final response = await _api.post<LoginResponseDto>(
        '/auth/login',
        body: {
          'employeeCode': account,
          'password': password,
          'deviceId': deviceId,
          'clientType': 'app',
          'takeover': takeover,
        },
        parse: (data) {
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Malformed login payload');
          }
          return LoginResponseDto.fromJson(data);
        },
      );

      final user = response.user.toEntity();
      await _session.writeToken(response.accessToken);
      await _session.writeUser(user);
      return user;
    } on ApiException catch (error) {
      throw AuthException(Failure(error.failureCode));
    } on FormatException {
      throw const AuthException(Failure(FailureCode.unknown));
    }
  }

  @override
  Future<void> heartbeat() async {
    try {
      await _api.post<void>(
        '/auth/heartbeat',
        parse: (_) {},
      );
    } on ApiException catch (error) {
      throw AuthException(Failure(error.failureCode));
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post<void>('/auth/logout', parse: (_) {});
    } on ApiException {
      // Local logout must still succeed when the server is unreachable.
    }
  }

  @override
  Future<User> me() async {
    try {
      final dto = await _api.get<UserDto>(
        '/auth/me',
        parse: (data) {
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Malformed user payload');
          }
          return UserDto.fromJson(data);
        },
      );

      final user = dto.toEntity();
      // 管理员可能改过显示名，回写一次本地缓存。
      await _session.writeUser(user);
      return user;
    } on ApiException catch (error) {
      throw AuthException(Failure(error.failureCode));
    } on FormatException {
      throw const AuthException(Failure(FailureCode.unknown));
    }
  }
}
