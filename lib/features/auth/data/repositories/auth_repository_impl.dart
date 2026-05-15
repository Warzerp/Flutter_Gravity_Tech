import '../../domain/repositories/auth_repository.dart';
import '../../domain/models/user.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../../../core/storage/auth_storage.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final AuthStorage authStorage;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.authStorage,
  });

  @override
  Future<User> login(String email, String password) async {
    final data = await remoteDatasource.login(email, password);
    // El backend responde: { "success": true, "data": { "token": "...", "user": {...} } }
    final token    = (data['data'] != null ? data['data']['token']
                                           : data['token']) as String;
    await authStorage.saveToken(token);
    final userData = (data['data'] != null ? data['data']['user']
                                           : data['user']) as Map<String, dynamic>;
    return User.fromJson(userData);
  }

  @override
  Future<User> register(String name, String email, String password) async {
    final data = await remoteDatasource.register(name, email, password);
    final token    = (data['data'] != null ? data['data']['token']
                                           : data['token']) as String;
    await authStorage.saveToken(token);
    final userData = (data['data'] != null ? data['data']['user']
                                           : data['user']) as Map<String, dynamic>;
    return User.fromJson(userData);
  }

  @override
  Future<void> logout() => authStorage.deleteToken();

  @override
  Future<User?> checkSession() async {
    final token = await authStorage.getToken();
    if (token == null) return null;
    try {
      // GET /api/auth/me → { "success": true, "data": { "user": {...} } }
      final data = await remoteDatasource.me();
      final userData = (data['data'] != null ? data['data']['user']
                                             : data['user']) as Map<String, dynamic>;
      return User.fromJson(userData);
    } catch (_) {
      // Token inválido o expirado: limpiarlo y forzar re-login
      await authStorage.deleteToken();
      return null;
    }
  }
}
