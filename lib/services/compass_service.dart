import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class CompassService {
  double _heading = 0;

  Stream<double> get headingStream async* {
    await for (final event in magnetometerEvents) {
      final x = event.x;
      final y = event.y;

      double angle = atan2(y, x);
      double degrees = angle * 180 / pi;
      degrees = (degrees + 360) % 360;

      _heading = degrees;
      yield _heading;
    }
  }
}
