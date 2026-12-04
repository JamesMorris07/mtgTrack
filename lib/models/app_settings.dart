import 'package:flutter/foundation.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  // we can add and remove from this list to edit the available options
  static const List<int> dragDelayPresetsMs = [0, 100, 200, 300, 500];
  static const Duration defaultDragDelay = Duration(milliseconds: 300);

  Duration _dragDelay = defaultDragDelay;
  Duration get dragDelay => _dragDelay;

  set dragDelay(Duration value) {
    if (_dragDelay == value) return;
    _dragDelay = value;
    notifyListeners();
  }
}
