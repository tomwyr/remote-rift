import 'package:time/time.dart';

import 'utils.dart';

mixin CountdownHaptics {
  void onCountdownTick(Duration remaining) {
    if (remaining >= .zero && remaining <= 5.seconds) {
      hapticFeedback();
    }
  }
}
