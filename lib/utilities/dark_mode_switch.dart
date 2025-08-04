import 'package:flutter/material.dart';

class DarkModeSwitch extends StatefulWidget {
  final bool initValue;
  final ValueChanged<bool> onChanged;

  const DarkModeSwitch({super.key, required this.initValue, required this.onChanged});

  @override
  State<DarkModeSwitch> createState() => _DarkModeSwitchState();
}

class _DarkModeSwitchState extends State<DarkModeSwitch> {
  late bool isOn;

  @override
  void initState() {
    super.initState();
    isOn = widget.initValue;
  }

  void toggleSwitch()
  {
    setState(() {
      isOn = !isOn;
    });
    widget.onChanged(isOn);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: toggleSwitch,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        height: 38,
        decoration: BoxDecoration(
          color: isOn? Colors.green : Colors.grey,
          borderRadius: BorderRadius.circular(8)
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 150),
              alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 3),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8)
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

    );
  }
}