import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

extension CalculatorColors on FColors {
  Color get calculatorAccent => brightness == Brightness.dark
      ? const Color(0xFF5EEAD4)
      : const Color(0xFF0F766E);
}
