import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/slide.dart';
import '../theme/app_theme.dart';

/// Simple card widget for options
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.index,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? AppColors.adapt(context, AppColors.greenTint) : (isSelected ? AppColors.terracotta.withValues(alpha: 0.1) : AppColors.adapt(context, AppColors.surface));
    final borderColor = isCorrect ? AppColors.green : (isSelected ? AppColors.terracotta : AppColors.adapt(context, AppColors.line));
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isCorrect ? AppColors.green : AppColors.adapt(context, AppColors.surface),
                borderRadius: BorderRadius.circular(10),
              ),
              child: isCorrect
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : Text('${index + 1}', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500, height: 1.35))),
          ],
        ),
      ),
    );
  }
}

/// Simple markdown body widget
class _MarkdownBody extends StatelessWidget {
  final String content;

  const _MarkdownBody({required this.content});

  @override
  Widget build(BuildContext context) {
    // Simple markdown rendering - in production use flutter_markdown
    return Text(content, style: const TextStyle(fontSize: 16, height: 1.5));
  }
}

/// Base slide widget interface
abstract class BaseSlideWidget extends StatelessWidget {
  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  const BaseSlideWidget({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });
}

/// Concept/explanation slide
class ConceptSlide extends BaseSlideWidget {
  const ConceptSlide({
    super.key,
    required super.slide,
    required super.onNext,
    required super.onPrevious,
    required super.onAnswer,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (slide.title.isNotEmpty) ...[
              Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.adapt(context, AppColors.ink),
              )),
              const SizedBox(height: 16),
            ],
            _MarkdownBody(content: slide.contentMarkdown),
            if (slide.explanation != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.terracotta.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Icon(Icons.school_outlined, size: 20, color: AppColors.foreground(context, AppColors.terracotta)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(slide.explanation!,
                        style:  TextStyle(color: AppColors.foreground(context, AppColors.terracotta), fontSize: 14, height: 1.5))),
                  ],
                ),
              ),
            ],
            if (slide.swahiliTranslation != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.adapt(context, AppColors.surface),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                     Icon(Icons.translate_outlined, size: 20, color: AppColors.adapt(context, AppColors.muted)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(slide.swahiliTranslation!,
                        style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14, height: 1.4))),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: slide.order > 0 ? onPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

/// Drill / multiple choice slide
class DrillSlide extends ConsumerWidget {
  const DrillSlide({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });

  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (slide.title.isNotEmpty) ...[
                  Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.ink))),
                  const SizedBox(height: 24),
                ],
                _MarkdownBody(content: slide.contentMarkdown),
                const SizedBox(height: 32),
                ...slide.options.asMap().entries.map((entry) {
                  final i = entry.key;
                  final opt = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OptionCard(
                      index: i,
                      text: opt.text,
                      isSelected: false,
                      isCorrect: opt.isCorrect,
                      onTap: () => onAnswer(i),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: slide.order > 0 ? onPrevious : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Next'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Minimal pair / pronunciation slide
class MinimalPairSlide extends ConsumerWidget {
  const MinimalPairSlide({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });

  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (slide.title.isNotEmpty) ...[
                    Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.ink))),
                    const SizedBox(height: 24),
                  ],
                  _MarkdownBody(content: slide.contentMarkdown),
                  const SizedBox(height: 32),
                  ...slide.options.asMap().entries.map((entry) {
                    final i = entry.key;
                    final opt = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OptionCard(
                        index: i,
                        text: opt.text,
                        isSelected: false,
                        isCorrect: opt.isCorrect,
                        onTap: () => onAnswer(i),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: slide.order > 0 ? onPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Cloze / fill-in-the-blank slide
class ClozeSlide extends ConsumerWidget {
  const ClozeSlide({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });

  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (slide.title.isNotEmpty) ...[
                    Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.ink))),
                    const SizedBox(height: 24),
                  ],
                  _MarkdownBody(content: slide.contentMarkdown),
                  const SizedBox(height: 32),
                  // Cloze input fields would go here
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: slide.order > 0 ? onPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Cultural / proverb slide
class CulturalSlide extends ConsumerWidget {
  const CulturalSlide({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });

  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (slide.title.isNotEmpty) ...[
                    Row(children: [
                       Icon(Icons.auto_awesome, color: AppColors.foreground(context, AppColors.terracotta), size: 24),
                      const SizedBox(width: 8),
                      Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.ink))),
                    ]),
                    const SizedBox(height: 24),
                  ],
                  _MarkdownBody(content: slide.contentMarkdown),
                  if (slide.explanation != null) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.auto_awesome, size: 20, color: AppColors.gold),
                          const SizedBox(width: 12),
                          Expanded(child: Text(slide.explanation!,
                              style:  TextStyle(color: AppColors.adapt(context, AppColors.ink), fontSize: 14, height: 1.5))),
                        ],
                      ),
                    ),
                  ],
                  if (slide.swahiliTranslation != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.adapt(context, AppColors.surface),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                           Icon(Icons.translate_outlined, size: 20, color: AppColors.adapt(context, AppColors.muted)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(slide.swahiliTranslation!,
                              style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14, height: 1.4))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: slide.order > 0 ? onPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Review / summary slide
class ReviewSlide extends ConsumerWidget {
  const ReviewSlide({
    super.key,
    required this.slide,
    required this.onNext,
    required this.onPrevious,
    required this.onAnswer,
  });

  final Slide slide;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final ValueChanged<int> onAnswer;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (slide.title.isNotEmpty) ...[
                    Text(slide.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.ink))),
                    const SizedBox(height: 24),
                  ],
                  _MarkdownBody(content: slide.contentMarkdown),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: slide.order > 0 ? onPrevious : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.terracotta, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

/// Factory to create the right slide widget
class SlideWidgetFactory {
  static Widget build({
    required Slide slide,
    required VoidCallback onNext,
    required VoidCallback onPrevious,
    required ValueChanged<int> onAnswer,
  }) {
    switch (slide.type) {
      case SlideType.drill:
        return DrillSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
      case SlideType.minimalPair:
        return MinimalPairSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
      case SlideType.cloze:
        return ClozeSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
      case SlideType.dialogue:
        return DrillSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer); // reuse drill
      case SlideType.cultural:
        return CulturalSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
      case SlideType.review:
        return ReviewSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
      case SlideType.concept:
      default:
        return ConceptSlide(slide: slide, onNext: onNext, onPrevious: onPrevious, onAnswer: onAnswer);
    }
  }
}