import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants/colors.dart';



void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        brightness: Brightness.dark,

        scaffoldBackgroundColor: const Color(0xFF1F1E1E),

        appBarTheme: const AppBarTheme(
          backgroundColor: scrollBg,
          foregroundColor: scrollDark,
          elevation: 4,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: scrollBg,
            foregroundColor: scrollDark,
            textStyle: GoogleFonts.cinzel(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: scrollBorder, width: 2),
            ),
            elevation: 6,
            shadowColor: Colors.black54,
          ),
        ),

        textTheme: GoogleFonts.cinzelTextTheme(
          ThemeData.dark().textTheme.copyWith(
            bodyMedium: const TextStyle(color: scrollDark),
          ),
        ),
      ),

      title: 'Dice Roller',
      home: DicePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DicePage extends StatefulWidget {
  const DicePage({super.key});

  @override
  State<DicePage> createState() => _DicePageState();
}

class _DicePageState extends State<DicePage> {
  final Random _random = Random();
  List<int> diceRolls = [1, 1]; //two dice
  int diceTotal = 2;

  final List<String> rollHistory = [];
  static const int maxHistory = 5;

  bool isRolling = false;
  Timer? _timer;

  void rollDiceRapid() {
    if (isRolling) return;

    setState(() {
      isRolling = true;
    });

    int ticks = 0;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return;

      setState(() {
        // Roll both dice
        diceRolls = List.generate(2, (_) => _random.nextInt(6) + 1);
      });

      ticks++;

      if (ticks >= 14) {
        timer.cancel();

        final total = diceRolls.reduce((a, b) => a + b);

        setState(() {
          diceTotal = total;

          rollHistory.insert(
            0,
            '${diceRolls[0]} + ${diceRolls[1]} = $total',
          );

          if (rollHistory.length > maxHistory) {
            rollHistory.removeLast();
          }

          isRolling = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 31, 30, 30),
      appBar: AppBar(title: const Text('Dice Roller')),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Two dice side by side
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: diceRolls.map((roll) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 120),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: TweenSequence<double>([
                              TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 50),
                              TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 50),
                            ]).animate(animation),
                            child: RotationTransition(
                              turns: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: Image.asset(
                          'assets/images/dice$roll.png',
                          key: ValueKey(roll),
                          width: 100,
                          height: 100,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    'Total: $diceTotal',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  'Recent Rolls',
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                Column(
                  children: rollHistory.map((roll) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        roll,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: isRolling ? null : rollDiceRapid,
                  child: Text(isRolling ? 'Rolling...' : 'Roll Dice'),
                ),
              ],
            ),
          ),
          Positioned(
            top: -20,
            left: 0,
            child: Image.asset(
              'assets/images/dragon.png',
              width: 400,
              height: 300,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: Image.asset(
              'assets/images/pngwing.com.png',
              width: 150,
              height: 300,
            ),
          ),
        ],
      ),
    );
  }
}

