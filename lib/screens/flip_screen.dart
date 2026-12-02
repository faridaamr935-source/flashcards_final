
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card.dart';

class FlipScreen extends StatefulWidget {
  final List<Flashcard> cards;

  const FlipScreen({super.key, required this.cards});

  @override
  State<FlipScreen> createState() => _FlipScreenState();
}

class _FlipScreenState extends State<FlipScreen> {
  int _i = 0;
  bool _back = false;

  Widget _face(String text, String? sub, bool isBack) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 300),
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isBack
              ? const [
                  Color(0xFF8B78D6),
                  Color(0xFF7662C9),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFEDE8FC),
                ],
        ),

        borderRadius: BorderRadius.circular(30),

        border: Border.all(
          color: isBack
              ? Colors.white.withOpacity(0.2)
              : const Color(0xFFE2DAF8),
        ),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7662C9).withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isBack ? Icons.lightbulb_rounded : Icons.style_rounded,
            size: 40,
            color: isBack ? Colors.white70 : const Color(0xFF7662C9),
          ),

          const SizedBox(height: 25),

          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: isBack
                  ? Colors.white
                  : const Color(0xFF30254E),
            ),
          ),

          if (sub != null && sub.isNotEmpty) ...[
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
              ),

              child: Text(
                sub,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _go(int d) {
    setState(() {
      _i = (_i + d).clamp(0, widget.cards.length - 1);
      _back = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.cards[_i];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F5FC),
        elevation: 0,

        title: const Text(
          'Flip Cards',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),

              child: Column(
                children: [

                  // Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'YOUR PROGRESS',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Color(0xFF7662C9),
                        ),
                      ),

                      Text(
                        '${_i + 1} / ${widget.cards.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF30254E),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),

                    child: LinearProgressIndicator(
                      value: (_i + 1) / widget.cards.length,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                        Color(0xFF7662C9),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Flashcard
                  GestureDetector(
                    onTap: () => setState(() => _back = !_back),

                    child: TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: _back ? pi : 0,
                      ),

                      duration: const Duration(milliseconds: 500),

                      curve: Curves.easeInOut,

                      builder: (_, v, __) {
                        final bool showBack = v >= pi / 2;

                        return Transform(
                          alignment: Alignment.center,

                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(v),

                          child: showBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(pi),

                                  child: _face(
                                    c.back,
                                    c.example,
                                    true,
                                  ),
                                )
                              : _face(
                                  c.front,
                                  null,
                                  false,
                                ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Flip hint
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),

                    decoration: BoxDecoration(
                      color: const Color(0xFFE9E3FC),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          color: Color(0xFF7662C9),
                        ),

                        SizedBox(width: 8),

                        Text(
                          'Tap the card to reveal the answer',
                          style: TextStyle(
                            color: Color(0xFF7662C9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Navigation
                  Row(
                    children: [

                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _i > 0 ? () => _go(-1) : null,

                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 55),
                            foregroundColor: const Color(0xFF7662C9),
                            side: const BorderSide(
                              color: Color(0xFF7662C9),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),

                          icon: const Icon(Icons.arrow_back_rounded),

                          label: const Text('Previous'),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _i < widget.cards.length - 1
                              ? () => _go(1)
                              : null,

                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 55),
                            backgroundColor: const Color(0xFF7662C9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),

                          icon: const Icon(Icons.arrow_forward_rounded),

                          label: const Text('Next'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

