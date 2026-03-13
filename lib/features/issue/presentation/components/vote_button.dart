import 'package:flutter/material.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class VoteButton extends StatelessWidget {
  final bool hasVoted;
  final VoidCallback onVote;

  const VoteButton({
    super.key,
    required this.hasVoted,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: hasVoted
          ? GestureDetector(
              onTap: onVote,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.customColors.bgStatusResolved,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: context.customColors.statusResolved
                          .withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: context.customColors.statusResolved),
                    const SizedBox(width: 8),
                    Text(
                      'Вы поддержали эту проблему',
                      style: TextStyle(
                        color: context.customColors.statusResolved,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : FilledButton(
              onPressed: onVote,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text(
                'Поддержать проблему',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
    );
  }
}
