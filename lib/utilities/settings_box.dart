import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study_app/utilities/max_value_input_formater.dart';
import 'package:study_app/utilities/min_value_input_formater.dart';

class SettingsBox extends StatefulWidget {
  final int initValue;
  final int maxValue;
  final String fieldName;
  final String header;
  final String footer;
  final ValueChanged<int> onValueChanged;
  final double width;

  const SettingsBox({super.key, required this.width, required this.onValueChanged, required this.initValue, required this.maxValue, required this.fieldName, required this.header, required this.footer});

  @override
  State<SettingsBox> createState() => _SettingsBoxState();
}

class _SettingsBoxState extends State<SettingsBox> {
  late TextEditingController myController;

  @override
  void initState() {
    super.initState();
    myController = TextEditingController(text: widget.initValue.toString());
  }

  void updateDatabase(int value)
  {
    widget.onValueChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(widget.header, style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15
        ),),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Decrese number by 1
            IconButton(onPressed: () {
              int value = int.parse(myController.text);
              if(value > 1)
              {
                value = value - 1;
                updateDatabase(value);
              }
              setState(() {
                  myController.text = (value).toString();
              });
            }, icon: Icon(Icons.arrow_back_ios_rounded)),
            // Dispay and edit number manualy
            SizedBox(
              width: widget.width,
              child: TextField(
                textAlign: TextAlign.center,
                controller: myController,         
                keyboardType: TextInputType.number,
                inputFormatters: [
                  MinValueInputFormater(),
                  MaxValueInputFormater(widget.maxValue),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  border: OutlineInputBorder()
                ),
                onChanged: (value) {
                  updateDatabase(int.parse(value));
                },
              ),
            ),
            // Increse number by 1
            IconButton(onPressed: () {
              int value = int.parse(myController.text);
              if(value < widget.maxValue)
              {
                value = value + 1;
                updateDatabase(value);
              }
              setState(() {
                  myController.text = (value).toString();
              });
            }, icon: Icon(Icons.arrow_forward_ios_rounded))
          ],
        ),
        Text(widget.footer)
      ],
    );
  }
}