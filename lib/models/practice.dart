import 'dart:convert';

/// Practice session models for the redesigned practice screen

enum PracticeSource { daily, generated, mixed, cached, review, challenge, mistakes }

enum QuestionType { multipleChoice, cloze }

class PracticeSession {
  const PracticeSession({
    required this.id,
    required this.createdAt,
    required this.questions,
    this.currentIndex = 0,
    this.isCompleted = false,
    required this.source,
    this.completedAt,
    this.score,
  });

  final String id;
  final DateTime createdAt;
  final List<PracticeQuestion> questions;
  final int currentIndex;
  final bool isCompleted;
  final PracticeSource source;
  final DateTime? completedAt;
  final int? score;

  int get answeredCount => questions.where((q) => q.isAnswered).length;
  int get correctCount => questions.where((q) => q.isAnswered && q.userAnswer == q.correctIndex).length;
  PracticeQuestion get currentQuestion => questions[currentIndex];

  PracticeSession copyWith({
    String? id,
    DateTime? createdAt,
    List<PracticeQuestion>? questions,
    int? currentIndex,
    bool? isCompleted,
    PracticeSource? source,
    DateTime? completedAt,
    int? score,
  }) => PracticeSession(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        questions: questions ?? this.questions,
        currentIndex: currentIndex ?? this.currentIndex,
        isCompleted: isCompleted ?? this.isCompleted,
        source: source ?? this.source,
        completedAt: completedAt ?? this.completedAt,
        score: score ?? this.score,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'questions': questions.map((q) => q.toJson()).toList(),
        'currentIndex': currentIndex,
        'isCompleted': isCompleted,
        'source': source.name,
        'completedAt': completedAt?.toIso8601String(),
        'score': score,
      };

  factory PracticeSession.fromJson(Map<String, dynamic> json) => PracticeSession(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        questions: (json['questions'] as List).map((q) => PracticeQuestion.fromJson(q as Map<String, dynamic>)).toList(),
        currentIndex: json['currentIndex'] as int,
        isCompleted: json['isCompleted'] as bool,
        source: PracticeSource.values.byName(json['source'] as String),
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
        score: json['score'] as int?,
      );
}

class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.swahili,
    this.type = QuestionType.multipleChoice,
    this.clozeAnswer,
    this.isArchived = false,
    this.isAnswered = false,
    this.userAnswer,
    this.answeredAt,
    this.repetitions = 0,
    this.easeFactor = 2.5,
    this.intervalDays = 1,
    this.nextReview,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String swahili;
  final QuestionType type;
  final String? clozeAnswer; // for cloze/fill-in-blank
  final bool isArchived;
  final bool isAnswered;
  final int? userAnswer;
  final DateTime? answeredAt;
  // SM-2 fields for archived review
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime? nextReview;

  // Get options as JSON string for database storage
  String get optionsJson => jsonEncode(options);

  PracticeQuestion copyWith({
    String? id,
    String? prompt,
    List<String>? options,
    int? correctIndex,
    String? explanation,
    String? swahili,
    QuestionType? type,
    String? clozeAnswer,
    bool? isArchived,
    bool? isAnswered,
    int? userAnswer,
    DateTime? answeredAt,
    int? repetitions,
    double? easeFactor,
    int? intervalDays,
    DateTime? nextReview,
  }) => PracticeQuestion(
        id: id ?? this.id,
        prompt: prompt ?? this.prompt,
        options: options ?? this.options,
        correctIndex: correctIndex ?? this.correctIndex,
        explanation: explanation ?? this.explanation,
        swahili: swahili ?? this.swahili,
        type: type ?? this.type,
        clozeAnswer: clozeAnswer ?? this.clozeAnswer,
        isArchived: isArchived ?? this.isArchived,
        isAnswered: isAnswered ?? this.isAnswered,
        userAnswer: userAnswer ?? this.userAnswer,
        answeredAt: answeredAt ?? this.answeredAt,
        repetitions: repetitions ?? this.repetitions,
        easeFactor: easeFactor ?? this.easeFactor,
        intervalDays: intervalDays ?? this.intervalDays,
        nextReview: nextReview ?? this.nextReview,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'swahili': swahili,
        'type': type.name,
        'clozeAnswer': clozeAnswer,
        'isArchived': isArchived,
        'isAnswered': isAnswered,
        'userAnswer': userAnswer,
        'answeredAt': answeredAt?.toIso8601String(),
        'repetitions': repetitions,
        'easeFactor': easeFactor,
        'intervalDays': intervalDays,
        'nextReview': nextReview?.toIso8601String(),
      };

  factory PracticeQuestion.fromJson(Map<String, dynamic> json) => PracticeQuestion(
        id: json['id'] as String,
        prompt: json['prompt'] as String,
        options: (json['options'] as List).cast<String>(),
        correctIndex: json['correctIndex'] as int,
        explanation: json['explanation'] as String,
        swahili: json['swahili'] as String,
        type: QuestionType.values.byName(json['type'] as String),
        clozeAnswer: json['clozeAnswer'] as String?,
        isArchived: json['isArchived'] as bool? ?? false,
        isAnswered: json['isAnswered'] as bool? ?? false,
        userAnswer: json['userAnswer'] as int?,
        answeredAt: json['answeredAt'] != null ? DateTime.parse(json['answeredAt'] as String) : null,
        repetitions: json['repetitions'] as int? ?? 0,
        easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
        intervalDays: json['intervalDays'] as int? ?? 1,
        nextReview: json['nextReview'] != null ? DateTime.parse(json['nextReview'] as String) : null,
      );
}