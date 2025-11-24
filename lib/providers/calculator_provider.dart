import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/calculator_logic.dart';
import '../models/calculation_history.dart';

enum CalculatorMode { basic, scientific, programmer }

class CalculatorProvider extends ChangeNotifier {
  String expression = '';
  String result = '';
  String error = '';
  CalculatorMode mode = CalculatorMode.scientific;
  bool angleIsDegrees = true;
  double memoryValue = 0.0;
  List<CalculationHistory> history = [];

  CalculatorProvider() {
    _loadPrefs();
  }

  void setMode(CalculatorMode m) {
    mode = m;
    notifyListeners();
    _savePrefs();
  }

  void append(String s) {
    expression += s;
    notifyListeners();
  }

  void clear() {
    expression = '';
    result = '';
    error = '';
    notifyListeners();
  }

  void backspace() {
    if (expression.isNotEmpty) expression = expression.substring(0, expression.length - 1);
    notifyListeners();
  }

  void evaluate() {
    try {
      final r = CalculatorLogic.evaluateExpression(expression, deg: angleIsDegrees);
      result = r;
      error = '';
      _addHistory(expression, result);
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
    _savePrefs();
  }

  void toggleAngleMode() {
    angleIsDegrees = !angleIsDegrees;
    notifyListeners();
    _savePrefs();
  }

  void memoryAdd(double v) {
    memoryValue += v;
    notifyListeners();
    _savePrefs();
  }

  void memoryClear() {
    memoryValue = 0.0;
    notifyListeners();
    _savePrefs();
  }

  void memoryRecall() {
    expression += memoryValue.toString();
    notifyListeners();
  }

  void _addHistory(String expr, String res) async {
    final h = CalculationHistory(expression: expr, result: res, timestamp: DateTime.now());
    history.insert(0, h);
    if (history.length > 50) history = history.sublist(0, 50);
    notifyListeners();
    _savePrefs();
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('last_expression', expression);
    prefs.setString('last_result', result);
    prefs.setBool('angle_degrees', angleIsDegrees);
    prefs.setDouble('memory_value', memoryValue);
    prefs.setString('mode', mode.toString());
    // save history simple as json-like strings
    prefs.setStringList('history', history.map((h) => '${h.timestamp.toIso8601String()}||${h.expression}||${h.result}').toList());
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    expression = prefs.getString('last_expression') ?? '';
    result = prefs.getString('last_result') ?? '';
    angleIsDegrees = prefs.getBool('angle_degrees') ?? true;
    memoryValue = prefs.getDouble('memory_value') ?? 0.0;
    final m = prefs.getString('mode');
    if (m != null && m.contains('basic')) mode = CalculatorMode.basic;
    else if (m != null && m.contains('programmer')) mode = CalculatorMode.programmer;
    else mode = CalculatorMode.scientific;
    final list = prefs.getStringList('history') ?? [];
    history = list.map((s) {
      final parts = s.split('||');
      return CalculationHistory(
        timestamp: DateTime.parse(parts[0]),
        expression: parts.length>1?parts[1]:'',
        result: parts.length>2?parts[2]:'',
      );
    }).toList();
    notifyListeners();
  }
}
