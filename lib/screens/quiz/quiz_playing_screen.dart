import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/state_views.dart';
import '../../models/question_model.dart';
import '../../providers/app_providers.dart';
import '../../routes/app_router.dart';

class QuizPlayingScreen extends ConsumerStatefulWidget {
  final String quizId;
  const QuizPlayingScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizPlayingScreen> createState() => _QuizPlayingScreenState();
}

class _QuizPlayingScreenState extends ConsumerState<QuizPlayingScreen> {
  QuizStartSession? _session;
  final Map<String, int> _answers = {};
  final Map<String, bool> _marked = {};
  int _currentIndex = 0;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final session = await ref.read(apiServiceProvider).startQuiz(widget.quizId);
      if (!mounted) return;
      if (session.expired && session.expiredResultId != null) {
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.detailedResult,
          arguments: session.expiredResultId!,
        );
        return;
      }

      setState(() {
        _session = session;
        _answers.addAll(session.savedAnswers);
        _marked.addAll(session.savedMarks);
        _remainingSeconds = session.remainingSeconds;
        _loading = false;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        if (_remainingSeconds <= 1) {
          t.cancel();
          setState(() => _remainingSeconds = 0);
          _submitQuiz(autoSubmitted: true);
        } else {
          setState(() => _remainingSeconds -= 1);
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _confirmSubmit() async {
    final total = _session?.questions.length ?? 0;
    final answered = _answers.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Quiz?'),
        content: Text('You answered $answered out of $total questions. Are you sure you want to submit?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Review')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );

    if (confirmed == true) {
      _submitQuiz(autoSubmitted: false);
    }
  }

  Future<void> _submitQuiz({required bool autoSubmitted}) async {
    if (_submitting || _session == null) return;
    _timer?.cancel();
    setState(() => _submitting = true);

    try {
      final payloadAnswers = _session!.questions
          .map((q) => {
                'questionId': q.id,
                'selectedOptionIndex': _answers[q.id],
                'markedForReview': _marked[q.id] ?? false,
              })
          .toList();

      final result = await ref.read(apiServiceProvider).submitQuiz(
            quizId: widget.quizId,
            answers: payloadAnswers,
            autoSubmitted: autoSubmitted,
          );

      ref.invalidate(dashboardProvider);
      ref.invalidate(resultsProvider);

      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.quizResult,
        arguments: result,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: LoadingView(message: 'Starting quiz...'));
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: ErrorView(message: _error!, onRetry: _start),
      );
    }

    final questions = _session!.questions;
    final q = questions[_currentIndex];

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(_session!.quizTitle, style: const TextStyle(fontSize: 16)),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _remainingSeconds <= 60 ? AppColors.error.withValues(alpha: 0.14) : AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 18,
                    color: _remainingSeconds <= 60 ? AppColors.error : AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    Formatters.timer(_remainingSeconds),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _remainingSeconds <= 60 ? AppColors.error : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Question indicator strip
            SizedBox(
              height: 54,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: questions.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final item = questions[idx];
                  final isCurrent = idx == _currentIndex;
                  final isAnswered = _answers.containsKey(item.id);
                  final isMarked = _marked[item.id] == true;

                  Color bg = Theme.of(context).colorScheme.surfaceContainerHighest;
                  if (isMarked) {
                    bg = AppColors.warning.withValues(alpha: 0.25);
                  } else if (isAnswered) {
                    bg = AppColors.success.withValues(alpha: 0.25);
                  }

                  return InkWell(
                    onTap: () => setState(() => _currentIndex = idx),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                        border: isCurrent ? Border.all(color: AppColors.primary, width: 2) : null,
                      ),
                      child: Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: SingleChildScrollView(
                  key: ValueKey(q.id),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Question ${_currentIndex + 1} of ${questions.length}',
                            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() => _marked[q.id] = !(_marked[q.id] ?? false)),
                            icon: Icon(
                              _marked[q.id] == true ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                              color: AppColors.warning,
                            ),
                            label: Text(_marked[q.id] == true ? 'Marked' : 'Mark for Review'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            q.questionText,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(q.options.length, (optIdx) {
                        final selected = _answers[q.id] == optIdx;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary.withValues(alpha: 0.08)
                                : Theme.of(context).cardTheme.color,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? AppColors.primary : Theme.of(context).dividerColor,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => setState(() => _answers[q.id] = optIdx),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: selected ? AppColors.primary : Colors.grey.shade200,
                              foregroundColor: selected ? Colors.white : Colors.black87,
                              child: Text(String.fromCharCode(65 + optIdx), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            ),
                            title: Text(q.options[optIdx]),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    OutlinedButton(
                      onPressed: _currentIndex > 0 ? () => setState(() => _currentIndex -= 1) : null,
                      child: const Text('Previous'),
                    ),
                    const SizedBox(width: 10),
                    if (_currentIndex < questions.length - 1)
                      Expanded(
                        child: FilledButton(
                          onPressed: () => setState(() => _currentIndex += 1),
                          child: const Text('Next'),
                        ),
                      ),
                    if (_currentIndex < questions.length - 1) const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.success),
                        onPressed: _submitting ? null : _confirmSubmit,
                        child: Text(_submitting ? 'Submitting...' : 'Submit'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
