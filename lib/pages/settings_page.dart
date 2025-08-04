import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/database/local_database.dart';
import 'package:study_app/models/pomodoro_timer.dart';
import 'package:study_app/models/theme_provider.dart';
import 'package:study_app/notifications/notification_service.dart';
import 'package:study_app/utilities/dark_mode_switch.dart';
import 'package:study_app/utilities/rect_button.dart';
import 'package:study_app/utilities/settings_box.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late int focusValue;
  late int breakValue;
  late int numOfSessions;

  @override
  void initState() {
    super.initState();
    final db = context.read<LocalDatabase>();
    focusValue = db.focusTime;
    breakValue = db.breakTime;
    numOfSessions = db.sessions;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double boxWidth = screenWidth*0.2 > 100? 100 : screenWidth*0.2;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Dark mode", style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),),
                  const SizedBox(width: 20,),
                  DarkModeSwitch(
                    initValue: context.watch<LocalDatabase>().isDarkMode == 1, 
                    onChanged: (value) {
                      context.read<ThemeProvider>().toggleTheme();
                    },
                  ),
                ],
              ),
              const Divider(
                height: 60,
                indent: 20,
                endIndent: 20,
              ),
              Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SettingsBox(
                        width: boxWidth,
                        onValueChanged: (value) => setState(() => focusValue = value),
                        initValue: focusValue,
                        maxValue: 120,
                        fieldName: "focus",
                        header: "Session",
                        footer: "Minutes",
                      ),
                      SettingsBox(
                        width: boxWidth,
                        onValueChanged: (value) => setState(() => breakValue = value),
                        initValue: breakValue,
                        maxValue: 60,
                        fieldName: "break",
                        header: "Break",
                        footer: "Minutes",
                      )
                    ],
                ),
              SettingsBox(
                width: 100,
                onValueChanged: (value) => setState(() => numOfSessions = value),
                initValue: numOfSessions,
                maxValue: 12, 
                fieldName: "sessions", 
                header: "", 
                footer: "Number of sessions"
              ), 
              const Divider(
                height: 60,
                indent: 20,
                endIndent: 20,
              ),
              Center(
                child: ElevatedButton(
                    onPressed: () {
                      NotificationService().createDndBypassChannel();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      
                    ),
                    child: Text('Allow DND Override', style: TextStyle(
                      color: Theme.of(context).colorScheme.inversePrimary,
                    ),),
                  ),),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
                  child: Text('*Allow notifications to be sent when "Do Not Disturb" is active', textAlign: TextAlign.center,),
                ),
            ],
          ),
           Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: Row (
            mainAxisAlignment:  MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                width: 150,
                child: RectButton(
                  function: () async{
                    final db = context.read<LocalDatabase>();
                    final timer = context.read<PomodoroTimer>();
                
                    // Update focus and timer for focus
                    await db.updateFocus(focusValue);
                    timer.changeFocusTime(minutes: focusValue);
                
                    // Update break and timer for break
                    await db.updateBreak(breakValue);
                    timer.changeBreakTime(minutes: breakValue);
                
                    // Update number of sessions
                    await db.updateSessions(numOfSessions);
                    timer.changeSessions(num: numOfSessions);

                    // Reset completed sessions
                    await db.updateCompletedSession(0);
                    timer.changeCompletedSessions(num: 0);
                
                    Navigator.pushReplacementNamed(context, '/clock_page');
                  }, 
                  icon: Icons.save, 
                  buttonColor: Theme.of(context).colorScheme.primary, 
                  text: "Save settings", 
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
              ),
              SizedBox(
                width: 150,
                child: RectButton(
                  function: (){
                    Navigator.pushReplacementNamed(context, '/clock_page');
                  }, 
                  icon: Icons.close, 
                  buttonColor: Colors.transparent, 
                  text: "Cancel", 
                  color: Theme.of(context).colorScheme.inversePrimary,
                ),
              ),
            ]
            ),
           ),
        ],
      )
    );
  }
}