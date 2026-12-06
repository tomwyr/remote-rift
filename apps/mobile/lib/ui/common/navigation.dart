import 'package:flutter/widgets.dart';

extension ModalRouteNavigation on BuildContext {
  void popIfCurrent() {
    final route = ModalRoute.of(this);
    if (route case ModalRoute(isCurrent: true, :var navigator?)) {
      navigator.pop();
    }
  }
}
