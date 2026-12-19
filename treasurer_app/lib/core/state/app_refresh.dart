import 'package:flutter/foundation.dart';

/// Shared signal used by the tabs to refresh when data changes in any tab.
class AppRefresh extends ChangeNotifier {
  void notifyChanged() => notifyListeners();
}
