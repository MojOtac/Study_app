import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/database/local_database.dart';
import 'package:study_app/models/pomodoro_timer.dart';
import 'package:study_app/utilities/edit_daily_goal.dart';

class ClockPage extends StatelessWidget {
  const ClockPage({super.key});

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String formatTimeHours(int minutes){
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if(mins > 1 && hours > 0) {
      return '${hours.toString()} hours, ${mins.toString()} minutes';
    }
    if(mins > 1){
      return '${mins.toString()} minutes';
    }
    if (hours == 1) {
      return '${hours.toString()} hour';
    }
    return '${hours.toString()} hours';
  }

  String formatStreakDays(int value){
    if(value == 1) {
      return '$value day';
    }
    return '$value days';
  }

  @override
  Widget build(BuildContext context) {
    final int completedTime = context.watch<LocalDatabase>().completedTime;
    final int dailyGoal = context.watch<LocalDatabase>().dailyGoal;
    final int streak = context.watch<LocalDatabase>().streak;
    String? newDailyGoal = "";

    return Consumer<PomodoroTimer>(
          builder: (context, timer, child) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.pushReplacementNamed(context, '/settings_page'), icon: Icon(Icons.settings)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          Text('Daily goal', style: TextStyle(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.inversePrimary
          ),
          textAlign: TextAlign.center,),
          IconButton(onPressed: () {
            showDialog(context: context, builder: (context){
              return AlertDialog(
                content: EditDailyGoal(
                hintText: timer.getKeyByValue(dailyGoal),
                onValueChanged: (value) => newDailyGoal = value,
                onSaved: () {
                  Provider.of<LocalDatabase>(context, listen: false).updateDailyGoal(timer.timeStamps[newDailyGoal]!);
                  Navigator.of(context).pop();
                },),
              );
            });
          }, icon: Icon(Icons.edit_rounded, color: Theme.of(context).colorScheme.inversePrimary)
          ),
        ],)
        ),
      body:LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child:  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              completedTime >= dailyGoal ? 
                                  Icon(Icons.check, color: Colors.green,) :
                                  Icon(Icons.close, color: Colors.red,),
                              Text(timer.getKeyByValue(dailyGoal)),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 300,
                                height: 300,
                                child: CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.secondary,
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  value: 1 - (timer.secondsRemaining / (timer.isFocusSession ? timer.focusDuration : timer.breakDuration)),
                                  strokeWidth: 15,
                                ),
                              ),
                              Column(
                                children: [
                                  Text(timer.isFocusSession ? "Focus time" : "Break time"),
                                  Text(
                                  formatTime(timer.secondsRemaining),
                                  style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, ),
                                  textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ]
                          ),
                          
                          const SizedBox(height: 20),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: timer.isRunning ? timer.pause : timer.start,
                                child: Text(timer.isRunning ? 'Pause' : 'Start', style: TextStyle(
                                  color: Theme.of(context).colorScheme.inversePrimary,
                                ),),
                              ),
                              const SizedBox(width: 20),
                              ElevatedButton(
                                onPressed: timer.reset,
                                child: Text('Reset', style: TextStyle(
                                  color: Theme.of(context).colorScheme.inversePrimary,
                                ),),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 40,
                          ),
                          Text("Session: ", style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),),
                          Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 30, vertical: 5),
                          child:
                          LinearProgressIndicator(
                            borderRadius: BorderRadius.circular(4),
                            color: Theme.of(context).colorScheme.secondary,
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            value: timer.completedFocusSessions/timer.maxFocusSessions,
                            minHeight: 30,
                          ),),
                          Text('${timer.completedFocusSessions} / ${timer.maxFocusSessions}'),
                          const SizedBox(
                            height: 30,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Text("Completed:", style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),),
                                  Text(formatTimeHours(completedTime), style: TextStyle(
                                    fontSize: 18
                                  ),),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text("Streak: ", style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),),
                                  Text(formatStreakDays(streak), style: TextStyle(
                                    fontSize: 18
                                  ),)
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    );
  }
}