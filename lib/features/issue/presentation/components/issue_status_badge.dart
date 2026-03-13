import 'package:flutter/material.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class IssueStatusBadge extends StatelessWidget {
  final IssueStatus status;

  const IssueStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    String statusText;
    Color statusColor;
    Color statusBg;

    switch (status) {
      case IssueStatus.newIssue:
        statusText = 'Новое';
        statusColor = context.customColors.statusNew;
        statusBg = context.customColors.bgStatusNew;
      case IssueStatus.inProgress:
        statusText = 'В работе';
        statusColor = context.customColors.statusInProgress;
        statusBg = context.customColors.bgStatusInProgress;
      case IssueStatus.resolved:
        statusText = 'Решено';
        statusColor = context.customColors.statusResolved;
        statusBg = context.customColors.bgStatusResolved;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          color: statusColor,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}
