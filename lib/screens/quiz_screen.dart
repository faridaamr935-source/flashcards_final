
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card.dart';
import '../providers/card_provider.dart';
import '../services/stats_service.dart';
import 'summary_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Flashcard> cards;
  final bool timed;

  const QuizScreen({super.key, required this.cards, this.timed = false});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _secondsPerQuestion = 15;

  late final List<Flashcard> _q = [...widget.cards]..shuffle();

  final TextEditingController _ctrl = TextEditingController();
  final List<Flashcard> _mistakes = [];

  int _i = 0;
  int _score = 0;
  int _left = _secondsPerQuestion;

  bool? _correct;
  bool _timeUp = false;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    if (!widget.timed) return;

    _left = _secondsPerQuestion;
    _timeUp = false;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _correct != null) {
        timer.cancel();
        return;
      }

      if (_left <= 1) {
        timer.cancel();

        setState(() {
          _left = 0;
          _timeUp = true;
        });

        _check();
      } else {
        setState(() {
          _left--;
        });
      }
    });
  }

  void _check() {
    if (_correct != null) return;

    _timer?.cancel();

    final bool ok = !_timeUp &&
        _ctrl.text.trim().toLowerCase() ==
            _q[_i].back.trim().toLowerCase();

    setState(() {
      _correct = ok;
    });

    if (ok) {
      _score++;
    } else {
      _mistakes.add(_q[_i]);
    }
  }

  void _next() {
    if (_i + 1 >= _q.length) {
      _finish();
      return;
    }

    setState(() {
      _i++;
      _correct = null;
      _timeUp = false;
      _ctrl.clear();
    });

    _startTimer();
  }

  void _finish() {
    _timer?.cancel();

    context.read<CardProvider>().reviewAll(_q, _mistakes);
    context.read<StatsService>().record(_q.length, _score);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SummaryScreen(
          result: QuizResult(_score, _q.length, _mistakes),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Flashcard c = _q[_i];

    final Color timerColor = _left <= 5
        ? Colors.red
        : _left <= 10
            ? Colors.orange
            : const Color(0xFF7662C9);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F5FC),
        elevation: 0,
        title: Text(
          '${_i + 1} / ${_q.length}  |  Score: $_score',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Timer
                if (widget.timed) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.timer_rounded,
                              color: timerColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$_left seconds left',
                              style: TextStyle(
                                color: timerColor,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: _left / _secondsPerQuestion,
                            minHeight: 12,
                            backgroundColor: Colors.grey.shade200,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(timerColor),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],

                // Question card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      const Text(
                        'YOUR QUESTION',
                        style: TextStyle(
                          color: Color(0xFF7662C9),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Text(
                        c.front,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF30254E),
                        ),
                      ),

                      const SizedBox(height: 30),

                      TextField(
                        controller: _ctrl,
                        enabled: _correct == null,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: 'Type the meaning...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF7662C9),
                              width: 2,
                            ),
                          ),
                        ),
                        onSubmitted: (_) => _check(),
                      ),

                      const SizedBox(height: 20),

                      // Feedback
                      if (_correct != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _correct!
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _timeUp
                                    ? '⏰ Time is up!'
                                    : _correct!
                                        ? '✅ Correct!'
                                        : '❌ Incorrect!',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              if (!_correct!) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'Answer: ${c.back}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],

                      // Check / Next button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF7662C9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: _correct == null ? _check : _next,
                          child: Text(
                            _correct == null
                                ? 'Check Answer'
                                : 'Next',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
