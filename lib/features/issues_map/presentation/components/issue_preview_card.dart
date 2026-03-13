import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:loved_gorod/config/router/app_router.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class IssuePreviewCard extends StatelessWidget {
  final IssueEntity issue;

  const IssuePreviewCard({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.customColors.bgSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  issue.title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.customColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildStatusBadge(context, issue.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            issue.address,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: context.customColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${issue.votes} голосов',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  context.router.push(IssueDetailRoute(issue: issue));
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Подробнее"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, IssueStatus status) {
    String text;
    Color color;
    Color bg;
    switch (status) {
      case IssueStatus.newIssue:
        text = 'Новое';
        color = context.customColors.statusNew;
        bg = context.customColors.bgStatusNew;
        break;
      case IssueStatus.inProgress:
        text = 'В работе';
        color = context.customColors.statusInProgress;
        bg = context.customColors.bgStatusInProgress;
        break;
      case IssueStatus.resolved:
        text = 'Решено';
        color = context.customColors.statusResolved;
        bg = context.customColors.bgStatusResolved;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
