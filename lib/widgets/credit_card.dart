import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../learning/learner_path.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Attribution for a lesson taken from an openly licensed book: title,
/// author, translators, licence, link and what was changed.
class CreditCard extends StatelessWidget {
  const CreditCard({super.key, required this.credit});
  final LessonCredit credit;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13, height: 1.4);
    return SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.menu_book_outlined, size: 20, color: AppColors.foreground(context, AppColors.terracotta)),
        const SizedBox(width: 8),
        Expanded(child: Eyebrow('Story from ${credit.publisher}')),
      ]),
      const SizedBox(height: 8),
      Text(credit.line, style: const TextStyle(height: 1.4)),
      if (credit.englishTitle != null) ...[
        const SizedBox(height: 4),
        Text('English edition: “${credit.englishTitle}”.', style: muted),
      ],
      const SizedBox(height: 4),
      Text('Changes: ${credit.changes}', style: muted),
      const SizedBox(height: 4),
      SelectableText(credit.url, style: muted),
      Wrap(spacing: 4, children: [
        TextButton.icon(icon: const Icon(Icons.copy, size: 18), label: const Text('Copy story link'),
          onPressed: () => _copy(context, credit.url)),
        TextButton.icon(icon: const Icon(Icons.copy, size: 18), label: Text('Copy ${credit.licence} link'),
          onPressed: () => _copy(context, credit.licenceUrl)),
      ]),
    ]));
  }

  Future<void> _copy(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link copied. Open it in your browser.')));
    }
  }
}
