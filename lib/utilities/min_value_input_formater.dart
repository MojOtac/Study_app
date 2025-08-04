import 'package:flutter/services.dart';

class MinValueInputFormater extends TextInputFormatter{

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)
  {
    if(newValue.text.isEmpty) {
      return newValue;
    }
    final int value = int.tryParse(newValue.text) ?? 0;
    if(value < 1)
    {
      return oldValue; // reject change
    }
    return newValue;
  }
}