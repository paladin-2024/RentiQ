import 'package:flutter_bloc/flutter_bloc.dart';

import 'api.dart';

/// Data that comes from the network. Old [data] stays visible while reloading or after a failure.
class Loadable<T> {
  const Loadable({this.data, this.error, this.loading = false});
  final T? data;
  final String? error;
  final bool loading;
}

abstract class LoadCubit<T> extends Cubit<Loadable<T>> {
  LoadCubit() : super(const Loadable(loading: true));

  int _latest = 0;

  Future<T> fetch();

  Future<void> load({bool keepData = true}) async {
    final request = ++_latest;
    final old = keepData ? state.data : null;
    emit(Loadable(data: old, loading: true));
    Loadable<T> result;
    try {
      result = Loadable(data: await fetch());
    } on ApiFailure catch (e) {
      result = Loadable(data: old, error: e.code);
    }
    // A slower, older answer must not replace a newer one.
    if (!isClosed && request == _latest) emit(result);
  }
}
