class Flashcard {
  final String id;
  String front, back;
  String? example;
  int box; // 0 = new, 1-4 = learning, 5 = mastered
  DateTime nextReview;
  Flashcard({
    required this.id,
    required this.front,
    required this.back,
    this.example,
    this.box = 0,
    DateTime? nextReview,
  }) : nextReview = nextReview ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'front': front,
        'back': back,
        'example': example,
        'box': box,
        'nextReview': nextReview.toIso8601String(),
      };

  factory Flashcard.fromJson(Map<String, dynamic> j) => Flashcard(
        id: j['id'],
        front: j['front'],
        back: j['back'],
        example: j['example'],
        box: j['box'] ?? 0,
        nextReview: DateTime.parse(j['nextReview']),
      );
}

class QuizResult {
  final int score;
  final int total;
  final List<Flashcard> mistakes;
  QuizResult(this.score, this.total, this.mistakes);
}
