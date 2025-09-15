import 'package:flutter/material.dart';
import 'package:expressions/expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Johsua Calculator'), 
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String _display = '0';
  String _expression = '';
  bool _hasResult = false;

  void _onButtonPressed(String value) {
    setState(() {
      try {
        if (value == 'C') {
          // Clear functionality
          _display = '0';
          _expression = '';
          _hasResult = false;
        } else if (value == '=') {
          // Calculate result
          if (_expression.isNotEmpty) {
            _calculateResult();
          }
        } else if (value == 'x²') {
          // Handle square operation
          _handleSquare();
        } else {
          // Handle number and operator input
          _handleInput(value);
        }
      } catch (e) {
        _display = 'Error';
        _expression = '';
        _hasResult = false;
      }
    });
  }

  void _handleSquare() {
    try {
      // If we have a result, square the result
      if (_hasResult) {
        // Extract the result from the display (after the '=' sign)
        String resultStr = _display.split(' = ').last;
        double currentValue = double.parse(resultStr);
        double squared = currentValue * currentValue;
        
        // Format the squared result
        if (squared == squared.toInt()) {
          _display = '$resultStr² = ${squared.toInt()}';
        } else {
          _display = '$resultStr² = ${squared.toStringAsFixed(8).replaceAll(RegExp(r'([.]*0+)(?!.*\d)'), '')}';
        }
        _hasResult = true;
      } else if (_expression.isNotEmpty) {
        // If we're building an expression, evaluate what we have so far and square it
        String evalExpression = _expression
            .replaceAll('×', '*')
            .replaceAll('÷', '/')
            .replaceAll('%', ' % ');
        
        Expression exp = Expression.parse(evalExpression);
        final evaluator = const ExpressionEvaluator();
        var result = evaluator.eval(exp, {});
        
        if (result.isInfinite || result.isNaN) {
          _display = 'Error';
          _expression = '';
        } else {
          double squared = result * result;
          
          // Format the squared result
          if (squared == squared.toInt()) {
            _display = '($evalExpression)² = ${squared.toInt()}';
          } else {
            _display = '($evalExpression)² = ${squared.toStringAsFixed(8).replaceAll(RegExp(r'([.]*0+)(?!.*\d)'), '')}';
          }
          _hasResult = true;
        }
      } else {
        // If display shows a single number, square it
        double currentValue = double.parse(_display == '0' ? '0' : _display);
        double squared = currentValue * currentValue;
        
        // Format the squared result
        if (squared == squared.toInt()) {
          _display = '${currentValue.toInt()}² = ${squared.toInt()}';
        } else {
          _display = '${currentValue.toString()}² = ${squared.toStringAsFixed(8).replaceAll(RegExp(r'([.]*0+)(?!.*\d)'), '')}';
        }
        _hasResult = true;
      }
    } catch (e) {
      _display = 'Error';
      _expression = '';
      _hasResult = false;
    }
  }

  void _handleInput(String value) {
    if (_hasResult && _isOperator(value)) {
      // Continue with result if operator is pressed after calculation
      String resultStr = _display.split(' = ').last;
      _expression = resultStr + ' ' + value + ' ';
      _display = _expression;
      _hasResult = false;
    } else if (_hasResult) {
      // Start new calculation if number is pressed after result
      _expression = value;
      _display = value;
      _hasResult = false;
    } else {
      // Normal input handling
      if (_display == '0' && !_isOperator(value) && value != '.') {
        _display = value;
        _expression = value;
      } else {
        if (_isOperator(value)) {
          _expression += ' ' + value + ' ';
          _display = _expression;
        } else {
          _expression += value;
          _display = _expression;
        }
      }
    }
  }

  void _calculateResult() {
    try {
      // Replace display operators with expression-compatible operators
      String evalExpression = _expression
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('%', ' % '); // Handle modulo operator
      
      // Create expression context
      final Map<String, dynamic> context = {
        // Add any variables if needed
      };
      
      // Parse and evaluate the expression
      Expression exp = Expression.parse(evalExpression);
      final evaluator = const ExpressionEvaluator();
      var result = evaluator.eval(exp, context);
      
      // Handle division by zero and other edge cases
      if (result.isInfinite || result.isNaN) {
        _display = 'Error';
        _expression = '';
      } else {
        // Format result to remove unnecessary decimal places
        if (result == result.toInt()) {
          _display = _expression + ' = ' + result.toInt().toString();
        } else {
          _display = _expression + ' = ' + result.toStringAsFixed(8).replaceAll(RegExp(r'([.]*0+)(?!.*\d)'), '');
        }
        _hasResult = true;
      }
    } catch (e) {
      _display = 'Error';
      _expression = '';
      _hasResult = false;
    }
  }

  bool _isOperator(String value) {
    return ['+', '-', '×', '÷', '%'].contains(value);
  }

  Widget _buildButton(String text, {Color? color, Color? textColor}) {
    return Expanded(
      child: Container(
        height: 70,
        margin: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color ?? Colors.grey[200],
            foregroundColor: textColor ?? Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          onPressed: () => _onButtonPressed(text),
          child: Text(text),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _onButtonPressed method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Display area
          Container(
            padding: const EdgeInsets.all(20.0),
            width: double.infinity,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _display,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Button area
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Row 1: C, x^2, %,÷
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('C', color: Colors.red[300], textColor: Colors.white),
                        _buildButton('x²', color: Colors.purple[300], textColor: Colors.white),
                        _buildButton('%', color: Colors.orange[300], textColor: Colors.white),
                        _buildButton('÷', color: Colors.orange[300], textColor: Colors.white),
                      ],
                    ),
                  ),
                  // Row 2: 7, 8, 9, ×
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('×', color: Colors.orange[300], textColor: Colors.white),
                      ],
                    ),
                  ),
                  // Row 3: 4, 5, 6, -
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-', color: Colors.orange[300], textColor: Colors.white),
                      ],
                    ),
                  ),
                  // Row 4: 1, 2, 3, +
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+', color: Colors.orange[300], textColor: Colors.white),
                      ],
                    ),
                  ),
                  // Row 5: 0, ., =
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Container()), // Empty space
                        _buildButton('0'),
                        Expanded(child: Container()), // Empty space
                        _buildButton('.'),
                      ],
                    ),
                  ),
                  // Row 6: = button
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Container()), // Empty space
                        Expanded(child: Container()), // Empty space
                        Expanded(child: Container()), // Empty space
                        _buildButton('=', color: Colors.blue[300], textColor: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}