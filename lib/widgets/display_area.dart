import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../constants/text_styles.dart';

class DisplayArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final calc = Provider.of<CalculatorProvider>(context);
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        // swipe right to delete last character
        calc.backspace();
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                calc.expression,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 24),
              ),
            ),
            SizedBox(height: 8),
            AnimatedOpacity(
              opacity: 1,
              duration: Duration(milliseconds: 300),
              child: Text(
                calc.error.isNotEmpty ? calc.error : calc.result,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500, color: calc.error.isNotEmpty ? Colors.red : null),
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(calc.angleIsDegrees ? 'DEG' : 'RAD', style: TextStyle(fontSize: 12)),
                SizedBox(width: 12),
                if (calc.memoryValue != 0) Text('M', style: TextStyle(fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }
}
