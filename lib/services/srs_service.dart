import '../models/card.dart';

/// Leitner boxes: صح = box +1 ، غلط = رجوع لـ box 1
class SrsService {
  static const intervalsDays = [0, 1, 2, 4, 8, 16];

  static void review(Flashcard c, bool correct) {
    c.box = correct ? (c.box + 1).clamp(1, 5) : 1;
    c.nextReview = DateTime.now().add(Duration(days: intervalsDays[c.box]));
  }

  static List<Flashcard> due(List<Flashcard> all) =>
      all.where((c) => !c.nextReview.isAfter(DateTime.now())).toList();

  static bool isNew(Flashcard c) => c.box == 0;
  static bool isMastered(Flashcard c) => c.box >= 5;
  static bool isLearning(Flashcard c) => c.box >= 1 && c.box <= 4;
}
