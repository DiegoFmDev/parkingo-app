import 'package:flutter/foundation.dart';
import '../../domain/entities/registration.dart';

/// Estado de una operación: bloquea envíos duplicados y conserva el error visible.
class AuthOperation extends ChangeNotifier {
  bool busy = false;
  String? error;
  bool _disposed = false;
  Future<bool> run(Future<void> Function() action) async {
    if (busy || _disposed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'No se pudo completar la operación. Inténtalo nuevamente.';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
