import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:loved_gorod/components/app_snackbars.dart';
import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issue/presentation/bloc/issue_bloc.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

import '../components/issue_status_badge.dart';
import '../components/vote_button.dart';

@RoutePage()
class IssueDetailScreen extends StatefulWidget implements AutoRouteWrapper {
  final IssueEntity issue;

  const IssueDetailScreen({super.key, required this.issue});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<IssueBloc>(),
      child: this,
    );
  }

  @override
  State<IssueDetailScreen> createState() => _IssueDetailScreenState();
}

class _IssueDetailScreenState extends State<IssueDetailScreen> {
  bool _hasVoted = false;
  IssueEntity? _currentIssue;

  @override
  void initState() {
    super.initState();
    _currentIssue = widget.issue;
    final userState = context.read<UserBloc>().state;
    final userId = userState is UserAuthenticated ? userState.user.id : '';
    _hasVoted = _currentIssue!.voters.contains(userId);
  }

  void _vote() {
    final userState = context.read<UserBloc>().state;
    if (userState is! UserAuthenticated) return;
    
    setState(() {
      _hasVoted = !_hasVoted;
      if (_currentIssue != null) {
        final currentVoters = List<String>.from(_currentIssue!.voters);
        if (_hasVoted) {
          currentVoters.add(userState.user.id);
        } else {
          currentVoters.remove(userState.user.id);
        }
        _currentIssue = _currentIssue!.copyWith(voters: currentVoters);
      }
    });

    context.read<IssueBloc>().add(VoteForIssue(
      issueId: widget.issue.id,
      userId: userState.user.id,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final issue = _currentIssue ?? widget.issue;

    return BlocListener<IssueBloc, IssueState>(
      listener: (context, state) {
        if (state is IssueLoaded) {
          final updated = state.issues.where((i) => i.id == widget.issue.id);
          if (updated.isNotEmpty) {
            setState(() => _currentIssue = updated.first);
          }
        } else if (state is IssueActionError) {
          final userState = context.read<UserBloc>().state;
          if (userState is UserAuthenticated) {
            setState(() {
              _hasVoted = !_hasVoted;
              if (_currentIssue != null) {
                final currentVoters = List<String>.from(_currentIssue!.voters);
                if (_hasVoted) {
                  currentVoters.add(userState.user.id);
                } else {
                  currentVoters.remove(userState.user.id);
                }
                _currentIssue = _currentIssue!.copyWith(voters: currentVoters);
              }
            });
          }
          AppSnackbars.showError(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: context.customColors.bgSurface,
        body: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 300.0,
                    pinned: true,
                    backgroundColor: context.customColors.bgSurface,
                    elevation: 0,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: context.customColors.bgSurface.withValues(alpha: 0.9),
                        foregroundColor: context.customColors.textPrimary,
                      ),
                      onPressed: () => context.router.pop(),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: issue.imageUrl != null
                          ? Image.network(
                              issue.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: context.customColors.bgBody,
                                child: const Center(
                                  child: Text('Изображение отсутствует'),
                                ),
                              ),
                            )
                          : Container(
                              color: context.customColors.bgBody,
                              child: const Center(
                                child: Text('Изображение отсутствует'),
                              ),
                            ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IssueStatusBadge(status: issue.status),
                              Text(
                                DateFormat('dd.MM.yyyy').format(issue.createdAt),
                                style: TextStyle(color: context.customColors.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            issue.title,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: context.customColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Поддержка жителей',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.customColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${issue.votes}',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: context.customColors.textPrimary,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '  голосов',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: context.customColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Адрес',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.customColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                issue.address,
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  color: context.customColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Описание проблемы',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.customColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                issue.description,
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  color: context.customColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          VoteButton(
                            hasVoted: _hasVoted,
                            onVote: _vote,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
