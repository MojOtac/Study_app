import 'package:flutter/material.dart';

class RectButton extends StatelessWidget {

  final VoidCallback function;
  final IconData? icon;
  final String text;
  final Color? buttonColor;
  final Color? color;

  const RectButton({super.key, required this.function, required this.icon, required this.buttonColor, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: function,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color,),
            SizedBox(width: 6,),
            Text(text, style: TextStyle(
              color: color,
            ))
          ],
        ),
      ),
    );
  }
}