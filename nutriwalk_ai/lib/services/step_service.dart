import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class StepService extends ChangeNotifier {
  StreamSubscription<StepCount>? _sub;
  int _stepsToday = 0;
  int? _baseline;
  String _status = 'Not started';

  int get stepsToday => _stepsToday;
  String get status => _status;

  Future<void> init() async {
    await _request();
    try {
      _status = 'Listening';
      notifyListeners();
      _sub = Pedometer.stepCountStream.listen(
        (event) {
          _baseline ??= event.steps;
          _stepsToday = (event.steps - (_baseline ?? event.steps)).clamp(0, 999999);
          notifyListeners();
        },
        onError: (e) {
          _status = 'Pedometer error';
          notifyListeners();
        },
      );
    } catch (_) {
      _status = 'Pedometer not available';
      notifyListeners();
    }
  }

  Future<void> _request() async {
    // Android 10+ uses ACTIVITY_RECOGNITION. iOS requires Motion permission.
    await Permission.activityRecognition.request();
  }

  void resetBaseline() {
    _baseline = null;
    _stepsToday = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
