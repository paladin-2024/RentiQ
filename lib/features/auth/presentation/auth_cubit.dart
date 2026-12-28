import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth.dart';

class AuthState {
  const AuthState({this.user, this.ready = true});
  final User? user;

  /// False only while the saved session is being read at startup.
  final bool ready;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthState(ready: false)) {
    _repo.onSessionExpired = signOut;
  }
  final AuthRepository _repo;

  Future<void> restore() async => emit(AuthState(user: await _repo.restore()));

  Future<void> signIn(String email, String password) async =>
      emit(AuthState(user: await _repo.signIn(email, password)));

  Future<void> register(Registration r) async => emit(AuthState(user: await _repo.register(r)));

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthState());
  }
}
