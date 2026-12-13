enum SlideType {
  concept,
  drill,
  minimalPair,
  cloze,
  dialogue,
  cultural,
  review,
}

enum SwipeDirection { none, left, right }

class Slide {
  const Slide({
    required this.id,
    required this.lessonId,
    required this.order,
    required this.type,
    required this.title,
    required this.contentMarkdown,
    this.audioAsset,
    this.options = const [],
    this.explanation,
    this.swahiliTranslation,
    this.grammarRef,
    this.xpReward = 10,
    this.swipeDirection = SwipeDirection.none,
  });

  final String id;
  final String lessonId;
  final int order;
  final SlideType type;
  final String title;
  final String contentMarkdown;
  final String? audioAsset;
  final List<SlideOption> options;
  final String? explanation;
  final String? swahiliTranslation;
  final String? grammarRef;
  final int xpReward;
  final SwipeDirection swipeDirection;

  factory Slide.fromJson(Map<String, dynamic> json) => Slide(
        id: json['id'] as String,
        lessonId: json['lessonId'] as String,
        order: json['order'] as int,
        type: SlideType.values.byName(json['type'] as String),
        title: json['title'] as String,
        contentMarkdown: json['contentMarkdown'] as String,
        audioAsset: json['audioAsset'] as String?,
        options: (json['options'] as List?)
                ?.map((e) => SlideOption.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        explanation: json['explanation'] as String?,
        swahiliTranslation: json['swahiliTranslation'] as String?,
        grammarRef: json['grammarRef'] as String?,
        xpReward: json['xpReward'] as int? ?? 10,
        swipeDirection: json['swipeDirection'] != null
            ? SwipeDirection.values.byName(json['swipeDirection'] as String)
            : SwipeDirection.none,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'lessonId': lessonId,
        'order': order,
        'type': type.name,
        'title': title,
        'contentMarkdown': contentMarkdown,
        if (audioAsset != null) 'audioAsset': audioAsset,
        'options': options.map((o) => o.toJson()).toList(),
        if (explanation != null) 'explanation': explanation,
        if (swahiliTranslation != null) 'swahiliTranslation': swahiliTranslation,
        if (grammarRef != null) 'grammarRef': grammarRef,
        'xpReward': xpReward,
        'swipeDirection': swipeDirection.name,
      };
}

class SlideOption {
  const SlideOption({
    required this.text,
    required this.isCorrect,
    this.explanation,
  });

  final String text;
  final bool isCorrect;
  final String? explanation;

  factory SlideOption.fromJson(Map<String, dynamic> json) => SlideOption(
        text: json['text'] as String,
        isCorrect: json['isCorrect'] as bool,
        explanation: json['explanation'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'text': text,
        'isCorrect': isCorrect,
        if (explanation != null) 'explanation': explanation,
      };
}