import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/card.dart';
import '../providers/card_provider.dart';
import '../services/stats_service.dart';
import 'add_card_screen.dart';
import 'flip_screen.dart';
import 'import_screen.dart';
import 'progress_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color purple = Color(0xFF7662C9);
  static const Color darkPurple = Color(0xFF30254E);
  static const Color bg = Color(0xFFF7F5FC);

  void _open(BuildContext c, Widget page) {
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));
  }

  void _withCards(
    BuildContext c,
    List<Flashcard> cards,
    Widget Function() page,
  ) {
    if (cards.isEmpty) {
      ScaffoldMessenger.of(c).showSnackBar(
        const SnackBar(content: Text('No cards available')),
      );
      return;
    }
    _open(c, page());
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CardProvider>();
    final s = context.watch<StatsService>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Flashly ✨',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 650;
          final contentWidth = constraints.maxWidth > 1000
              ? 900.0
              : constraints.maxWidth;

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: contentWidth,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                children: [
                  // Welcome header
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF8170D6),
                          Color(0xFF6351B3),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'YOUR STUDY SPACE',
                                style: TextStyle(
                                  color: Color(0xFFE4DFFF),
                                  letterSpacing: 1.5,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Ready to learn?',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Small steps, smarter learning.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            size: 45,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Stats
                  const Text(
                    'Your activity',
                    style: TextStyle(
                      color: darkPurple,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  GridView.count(
                    crossAxisCount: wide ? 3 : 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: wide ? 1.35 : 0.95,
                    children: [
                      _statCard(
                        'Day streak',
                        '${s.streak}',
                        Icons.local_fire_department,
                        const Color(0xFFE99A46),
                      ),
                      _statCard(
                        'Level',
                        '${s.level}',
                        Icons.star_rounded,
                        const Color(0xFF8A70D6),
                      ),
                      _statCard(
                        'Daily goal',
                        '${s.todayCount}/${s.dailyGoal}',
                        Icons.track_changes,
                        const Color(0xFF56A985),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Let\'s get started',
                    style: TextStyle(
                      color: darkPurple,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Choose how you want to study today.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),

                  const SizedBox(height: 16),

                  // Features
                  GridView.count(
                    crossAxisCount: wide ? 3 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: wide ? 1.25 : 0.95,
                    children: [
                      _featureCard(
                        title: 'My Cards',
                        subtitle: 'Browse your flashcards',
                        icon: Icons.style_rounded,
                        color: const Color(0xFF7662C9),
                        onTap: () => _open(context, const CardsScreen()),
                      ),
                      _featureCard(
                        title: 'Flip Mode',
                        subtitle: 'Learn at your pace',
                        icon: Icons.flip_rounded,
                        color: const Color(0xFF5C8FC9),
                        onTap: () => _withCards(
                          context,
                          p.cards,
                          () => FlipScreen(cards: p.cards),
                        ),
                      ),
                      _featureCard(
                        title: 'Typing Quiz',
                        subtitle: 'Test your memory',
                        icon: Icons.keyboard_rounded,
                        color: const Color(0xFF45A6A4),
                        onTap: () => _withCards(
                          context,
                          p.cards,
                          () => QuizScreen(cards: p.cards),
                        ),
                      ),
                      _featureCard(
                        title: 'Timer Quiz',
                        subtitle: 'Challenge yourself',
                        icon: Icons.timer_rounded,
                        color: const Color(0xFFE18A61),
                        onTap: () => _withCards(
                          context,
                          p.cards,
                          () => QuizScreen(cards: p.cards, timed: true),
                        ),
                      ),
                      _featureCard(
                        title: 'Review Due',
                        subtitle: '${p.due.length} cards to review',
                        icon: Icons.repeat_rounded,
                        color: const Color(0xFF75A65D),
                        onTap: () => _withCards(
                          context,
                          p.due,
                          () => QuizScreen(cards: p.due),
                        ),
                      ),
                      _featureCard(
                        title: 'Progress',
                        subtitle: 'Track your growth',
                        icon: Icons.bar_chart_rounded,
                        color: const Color(0xFFD16D9A),
                        onTap: () => _open(
                          context,
                          const ProgressScreen(),
                        ),
                      ),
                      _featureCard(
                        title: 'Import',
                        subtitle: 'Add new flashcards',
                        icon: Icons.file_upload_outlined,
                        color: const Color(0xFF647FC2),
                        onTap: () => _open(
                          context,
                          const ImportScreen(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}