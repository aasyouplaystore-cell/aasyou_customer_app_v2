import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// One full question and answer (the FAQ list page).
class QaCard extends StatelessWidget {
  final String question;
  final String answer;
  const QaCard({super.key, required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsCard(
      margin: const EdgeInsets.symmetric(vertical: DsSpace.xs + 2, horizontal: DsSpace.md),
      padding: const EdgeInsets.all(DsSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.35),
          ),
          const SizedBox(height: DsSpace.sm),
          Text(
            answer,
            style: TextStyle(fontSize: 14, color: ds.text, height: 1.45),
          ),
        ],
      ),
    );
  }
}
