import 'package:math_expressions/math_expressions.dart';
import 'dart:math' as math;

class CalculatorLogic {
  /// Evaluate a mathematical expression string using math_expressions package.
  /// deg: whether trig functions are in degrees (if true) or radians
  static String evaluateExpression(String expr, {bool deg = true}) {
    if (expr.trim().isEmpty) return '';
    // Replace unicode constants
    expr = expr.replaceAll('π', math.pi.toString());
    expr = expr.replaceAll('e', math.e.toString());
    // math_expressions supports many functions but requires 'sin' input in radians.
    // We'll wrap trig calls if deg==true
    if (deg) {
      // naive handling: replace sin(x) with sin(rad(x))
      expr = expr.replaceAllMapped(RegExp(r'sin\(([^)]+)\)'), (m) => 'sin((${m[1]})*${math.pi}/180)');
      expr = expr.replaceAllMapped(RegExp(r'cos\(([^)]+)\)'), (m) => 'cos((${m[1]})*${math.pi}/180)');
      expr = expr.replaceAllMapped(RegExp(r'tan\(([^)]+)\)'), (m) => 'tan((${m[1]})*${math.pi}/180)');
    }
    // replace unicode × and ÷
    expr = expr.replaceAll('×', '*').replaceAll('÷', '/');
    Parser p = Parser();
    Expression parsed = p.parse(expr);
    ContextModel cm = ContextModel();
    double eval = parsed.evaluate(EvaluationType.REAL, cm);
    // clean -0.0
    if (eval == 0) eval = 0;
    // Format
    String s = eval.toString();
    if (s.contains('.')) {
      // trim trailing zeros
      s = double.parse(s).toStringAsFixed(10);
      s = s.replaceFirst(RegExp(r'\.?(0+)\$'), '');
    }
    return s;
  }
}
