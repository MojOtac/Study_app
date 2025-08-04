import 'package:flutter/services.dart';

class MaxValueInputFormater extends TextInputFormatter{
  final int max;
  MaxValueInputFormater(this.max);

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)
  {
    if(newValue.text.isEmpty) {
      return newValue;
    }
    final int value = int.tryParse(newValue.text) ?? 0;
    if(value > max)
    {
      return oldValue; // reject change
    }
    return newValue;
  }
}