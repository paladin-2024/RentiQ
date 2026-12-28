import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/api.dart';
import '../domain/auth.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, [this._storage = const FlutterSecureStorage()]);
  final Api _api;
  final FlutterSecureStorage _storage;
  static const _key = 'session';

  @override
  set onSessionExpired(void Function() callback) => _api.onSessionExpired = callback;

  @override
  Future<User?> restore() async {
    try {
      final saved = await _storage.read(key: _key);
      return saved == null ? null : _open(jsonDecode(saved));
    } on PlatformException {
      return null; // unreadable keystore, for example after a device restore: sign in again
    }
  }

  @override
  Future<User> signIn(String email, String password) async =>
      _save(await _api.post('/auth/login', {'email': email, 'password': password}));

  @override
  Future<User> register(Registration r) async => _save(
    await _api.post('/auth/register', {
      'fullName': r.fullName,
      'email': r.email,
      'phone': r.phone,
      'password': r.password,
      if (r.companyName != null) 'company': {'name': r.companyName, 'city': r.companyCity!.name.toUpperCase()},
    }),
  );

  @override
  Future<void> signOut() async {
    _api.token = null;
    await _storage.delete(key: _key);
  }

  Future<User> _save(dynamic session) async {
    await _storage.write(key: _key, value: jsonEncode(session));
    return _open(session);
  }

  User _open(dynamic session) {
    _api.token = session['token'] as String;
    final u = session['user'];
    return User(
      id: u['id'],
      fullName: u['fullName'],
      email: u['email'],
      phone: u['phone'],
      companyName: u['companyName'],
    );
  }
}
