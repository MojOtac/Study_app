import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:study_app/database/local_database.dart';
import 'package:study_app/notifications/notification_service.dart';

class PomodoroTimer extends ChangeNotifier {
  int _focusDuration = 25 * 60; // default 25min
  int _breakDuration = 5 * 30; // default 5min
  int _maxFocusSessions = 4;

  int _completedFocusSessions = 0;
  int _secondsRemaining = 25 * 60; // default 25min
  int _completedTime = 0;
  bool _isRunning = false;
  bool _isFocusSession = true;

  Timer? _timer;
  
  final Map<String?, int> _timeOptions = {
  '30 minutes': 30,
  '1 hour': 60,
  '1 hour, 30 minutes': 90,
  '2 hours': 120,
  '2 hours, 30 minutes': 150,
  '3 hours': 180,
  '3 hours, 30 minutes': 210,
  '4 hours': 240,
  '5 hours': 300,
  '6 hours': 360,
  '7 hours': 420,
  '8 hours': 480,
  };

  int get secondsRemaining => _secondsRemaining;
  bool get isRunning => _isRunning;
  bool get isFocusSession => _isFocusSession;
  int get focusDuration => _focusDuration;
  int get breakDuration => _breakDuration;
  int get maxFocusSessions => _maxFocusSessions;
  int get completedFocusSessions => _completedFocusSessions;
  Map<String?, int> get timeStamps => _timeOptions;
  int get completedTime => _completedTime;

  // initalize values from database
  Future<void> initializeFromDB() async{
    final db = LocalDatabase();
    final focus = db.focusTime;
    final breakTime = db.breakTime;
    final sessions = db.sessions;
    final compTime = db.completedTime;
    final compSession = db.completedSession;

    changeFocusTime(minutes: focus);
    changeBreakTime(minutes: breakTime);
    changeSessions(num: sessions);
    changeCompletedTime(min: compTime);
    changeCompletedSessions(num: compSession);
  }

  void changeCompletedSessions({required int num})
  {
    _completedFocusSessions = num;
    notifyListeners();
  }

  // Change completedTime
  void changeCompletedTime({required int min})
  {
    _completedTime = min * 60;
    notifyListeners();
  }

  // Change number of sessions
  void changeSessions({required int num})
  {
    _maxFocusSessions = num;
    notifyListeners();
  }

  // Change session time
  void changeFocusTime({required int minutes})
  {
    _focusDuration = minutes * 60;
    if(_isFocusSession){
      _secondsRemaining = _focusDuration;
    }
    _resetState();
  }

  // Change break time
  void changeBreakTime({required int minutes})
  {
    _breakDuration = minutes * 60;
    if(!_isFocusSession){
      _secondsRemaining = _breakDuration;
    }
    _resetState();
  }

  String getKeyByValue(int value)
  {
    for(var entry in _timeOptions.entries)
    {
      if(entry.value == value)
      {
        return entry.key!;
      }
    }
    return "";
  }

  // Start the session
  Future<void> start() async{
    if (_isRunning) return;

    final db = LocalDatabase();
    await db.resetStreakIfNeeded();
    if(await db.resetCompletedTimeIfNewDay(false))
    {
      changeCompletedTime(min: 0);
    }

    if(_completedFocusSessions == _maxFocusSessions)
    {
      _completedFocusSessions = 0;
      await db.updateCompletedSession(0);
    }
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        if(isFocusSession)
        {
          _completedTime++;
        }
        _secondsRemaining--;
        notifyListeners();
      } else {
        // Send notification before swithcing to next session
        if(_isFocusSession){
          NotificationService().showNotification(
          id: 0,
          title: 'Pomodoro Complete',
          body: 'Time to take a break!',
          );
        }
        else{
          NotificationService().showNotification(
          id: 0,
          title: 'Break Complete',
          body: 'Time to go back to work!',
          );
        }
        _switchSession(); // resets the timer when it is finished
      }
    });
    notifyListeners();
  }

  // Pause session
  Future<void> pause() async{
    if (!_isRunning) return;
    _timer?.cancel();
    _isRunning = false;
    final db = LocalDatabase();
    await db.updateCompletedTime(_completedTime~/60);
    notifyListeners();
  }

  // Reset session
  void reset() {
    _timer?.cancel();
    _secondsRemaining = _isFocusSession ? _focusDuration : _breakDuration;
    _isRunning = false;
    notifyListeners();
  }

  // End session
  void stop() {
    _timer?.cancel();
    _secondsRemaining = _focusDuration;
    _isRunning = false;
    notifyListeners();
  }

  void _resetState(){
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  // Switch between focus and break
  Future<void> _switchSession() async
  {
    if(_isFocusSession)
    {
      _completedFocusSessions++;
      final db = LocalDatabase();
      await db.updateCompletedTime(_completedTime~/60);
      await db.updateCompletedSession(_completedFocusSessions);
    }

    if(_completedFocusSessions == _maxFocusSessions)
    {
      stop();
    }
    else
    {
      _isFocusSession = !_isFocusSession;
      _secondsRemaining = _isFocusSession ? _focusDuration : _breakDuration;
      notifyListeners();
      start(); // Automatically start the next session
    }
  }
}
