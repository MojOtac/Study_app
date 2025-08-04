import 'package:flutter/material.dart';
import 'package:study_app/utilities/rect_button.dart';

class EditDailyGoal extends StatefulWidget {
  final VoidCallback onSaved;
  final ValueChanged<String?> onValueChanged;
  final String hintText;

  const EditDailyGoal({super.key,required this.hintText, required this.onSaved, required this.onValueChanged});

  @override
  State<EditDailyGoal> createState() => _EditDailyGoalState();
}

class _EditDailyGoalState extends State<EditDailyGoal> {

  final List<String> options = ['30 minutes', '1 hour', '1 hour, 30 minutes', '2 hours', '2 hours, 30 minutes', '3 hours',
  '3 hours, 30 minutes', '4 hours', '5 hours', '6 hours', '7 hours', '8 hours'];

  @override
  Widget build(BuildContext context) {
    String? selectedTime = widget.hintText;
    return SizedBox(
      height: 120,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: DropdownButtonFormField<String>(
            borderRadius: BorderRadius.circular(8),
            decoration: InputDecoration(
              labelText: 'Daily goal',
              labelStyle: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary
              ),
              hint: Text(widget.hintText, style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary
              ),),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              )
            ),
            value: selectedTime,
            items: options.map((String value) {
              return DropdownMenuItem<String> (
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue)
            {
              widget.onValueChanged(newValue);
              setState(() {
                  selectedTime = newValue;
              });
            },
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RectButton(function: widget.onSaved, icon: Icons.save, buttonColor: Theme.of(context).colorScheme.primary, text: 'Save', color: Theme.of(context).colorScheme.inversePrimary),
            RectButton(function: () => Navigator.of(context).pop(), icon: Icons.close,buttonColor: Theme.of(context).colorScheme.surface , text: 'Cancel', color: Theme.of(context).colorScheme.inversePrimary),
          ],
        )  
        ]
      ),
    );
  }
}