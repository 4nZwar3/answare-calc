import 'package:flutter/services.dart';

/// Accept plain numbers, scientific notation and grouped thousands. Reject
/// malformed grouping instead of silently turning e.g. "1,2" into 12.
double? parseClipboardNumber(String text) {
  var input = text.trim().replaceAll('−', '-');
  if (RegExp(r'^[+-]?\d{1,3}([, \u00a0\u202f]\d{3})+(\.\d+)?$')
      .hasMatch(input)) {
    input = input.replaceAll(RegExp(r'[, \u00a0\u202f]'), '');
  }
  final number = double.tryParse(input);
  return number != null && number.isFinite ? number : null;
}

Future<double?> pasteNumber() async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  return parseClipboardNumber(data?.text ?? '');
}
