import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/state_views.dart';
import '../../models/typing_models.dart';
import '../../providers/app_providers.dart';

class TypingPracticeScreen extends ConsumerStatefulWidget {
  const TypingPracticeScreen({super.key});

  @override
  ConsumerState<TypingPracticeScreen> createState() => _TypingPracticeScreenState();
}

class _TypingPracticeScreenState extends ConsumerState<TypingPracticeScreen> {
  final TextEditingController _inputCtrl = TextEditingController();

  String _language = 'english';
  int _durationMinutes = 5;
  String? _selectedParagraphId;

  DateTime? _startedAt;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int _remainingSeconds = 5 * 60;
  int _totalMistakes = 0;
  int _correctKeystrokes = 0;
  int _backspaceCount = 0;
  String _prevText = '';

  bool _submitting = false;
  TypingResultModel? _submittedResult;

  @override
  void dispose() {
    _timer?.cancel();
    _inputCtrl.dispose();
    super.dispose();
  }

  void _resetSession({int? newDuration}) {
    final dur = newDuration ?? _durationMinutes;
    _timer?.cancel();
    _timer = null;
    _inputCtrl.clear();
    setState(() {
      _durationMinutes = dur;
      _startedAt = null;
      _elapsedSeconds = 0;
      _remainingSeconds = dur * 60;
      _totalMistakes = 0;
      _correctKeystrokes = 0;
      _backspaceCount = 0;
      _prevText = '';
      _submittedResult = null;
    });
  }

  void _startTimerIfNeeded(TypingParagraphModel paragraph) {
    if (_startedAt != null || _submittedResult != null) return;
    _startedAt = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _startedAt == null) return;
      final elapsed = DateTime.now().difference(_startedAt!).inSeconds.clamp(1, _durationMinutes * 60);
      final remaining = (_durationMinutes * 60) - elapsed;
      setState(() {
        _elapsedSeconds = elapsed;
        _remainingSeconds = remaining;
      });
      if (remaining <= 0) {
        _submitTest(paragraph, completedParagraph: false);
      }
    });
  }

  void _onTextChanged(String nextText, TypingParagraphModel paragraph) {
    if (_submittedResult != null) return;
    if (nextText.isNotEmpty) {
      _startTimerIfNeeded(paragraph);
    }

    if (nextText.length < _prevText.length) {
      _backspaceCount += (_prevText.length - nextText.length);
    } else if (nextText.length > _prevText.length) {
      final target = paragraph.content;
      for (int i = _prevText.length; i < nextText.length; i++) {
        if (i < target.length && nextText[i] == target[i]) {
          _correctKeystrokes++;
        } else {
          _totalMistakes++;
        }
      }
    }

    setState(() {
      _prevText = nextText;
    });

    if (nextText.length >= paragraph.content.length) {
      _submitTest(paragraph, completedParagraph: true);
    }
  }

  Future<void> _submitTest(TypingParagraphModel paragraph, {required bool completedParagraph}) async {
    if (_submitting || _submittedResult != null) return;
    _timer?.cancel();
    _timer = null;

    setState(() => _submitting = true);
    try {
      final typed = _inputCtrl.text;
      int uncorrected = 0;
      for (int i = 0; i < typed.length && i < paragraph.content.length; i++) {
        if (typed[i] != paragraph.content[i]) uncorrected++;
      }

      final res = await ref.read(apiServiceProvider).submitTypingTest(
            paragraphId: paragraph.id,
            paragraphTitle: paragraph.title,
            durationMinutes: _durationMinutes,
            timeTakenSeconds: _elapsedSeconds > 0 ? _elapsedSeconds : 1,
            totalTypedChars: typed.length,
            correctChars: _correctKeystrokes,
            totalMistakes: _totalMistakes,
            uncorrectedErrors: uncorrected,
            backspaceCount: _backspaceCount,
            completedParagraph: completedParagraph,
          );
      setState(() => _submittedResult = res);
      ref.invalidate(typingResultsProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _formatTime(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  List<TextSpan> _buildHighlightedSpans(String target, String typed, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spans = <TextSpan>[];
    final len = target.length;
    for (int i = 0; i < len; i++) {
      final ch = target[i];
      if (i < typed.length) {
        final isMatch = typed[i] == ch;
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(
              color: isMatch ? Colors.green.shade600 : Colors.red.shade600,
              backgroundColor: isMatch
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.red.withValues(alpha: 0.18),
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      } else if (i == typed.length) {
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(
              color: AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.18),
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: ch,
            style: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
          ),
        );
      }
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final parasAsync = ref.watch(typingParagraphsProvider);
    final historyAsync = ref.watch(typingResultsProvider);

    final mins = (_elapsedSeconds > 0 ? _elapsedSeconds : 1) / 60.0;
    final grossWpm = _startedAt != null ? (_inputCtrl.text.length / 5.0) / mins : 0.0;
    final netWpm = _startedAt != null ? (grossWpm - (_totalMistakes / mins)).clamp(0.0, 999.0) : 0.0;
    final attempts = _correctKeystrokes + _totalMistakes;
    final accuracy = attempts > 0 ? (_correctKeystrokes / attempts) * 100.0 : 100.0;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Typing Speed Lab'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Practice Test'),
              Tab(text: 'My History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Practice
            parasAsync.when(
              loading: () => const LoadingView(message: 'Loading typing passages...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(typingParagraphsProvider),
              ),
              data: (allParagraphs) {
                final filtered = allParagraphs.where((p) => p.language == _language).toList();
                final current = filtered.firstWhere(
                  (p) => p.id == _selectedParagraphId,
                  orElse: () => filtered.isNotEmpty
                      ? filtered.first
                      : (allParagraphs.isNotEmpty
                          ? allParagraphs.first
                          : TypingParagraphModel(id: '', title: 'No Passage', content: '')),
                );

                if (current.id.isEmpty) {
                  return const EmptyView(
                    icon: Icons.keyboard_outlined,
                    title: 'No typing passages available yet',
                  );
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Language & Duration controls
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('English'),
                          selected: _language == 'english',
                          onSelected: (_) {
                            setState(() {
                              _language = 'english';
                              _selectedParagraphId = null;
                            });
                            _resetSession();
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Hindi'),
                          selected: _language == 'hindi',
                          onSelected: (_) {
                            setState(() {
                              _language = 'hindi';
                              _selectedParagraphId = null;
                            });
                            _resetSession();
                          },
                        ),
                        const Spacer(),
                        DropdownButton<int>(
                          value: _durationMinutes,
                          items: const [5, 10, 15]
                              .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) _resetSession(newDuration: v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (filtered.length > 1)
                      DropdownButtonFormField<String>(
                        key: ValueKey('typing-para-$_language-${filtered.length}'),
                        initialValue: current.id,
                        decoration: const InputDecoration(labelText: 'Select Passage'),
                        items: filtered
                            .map((p) => DropdownMenuItem(value: p.id, child: Text(p.title)))
                            .toList(),
                        onChanged: (id) {
                          setState(() => _selectedParagraphId = id);
                          _resetSession();
                        },
                      ),
                    const SizedBox(height: 12),

                    // Live Metrics Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatChip(label: 'Time', value: _formatTime(_remainingSeconds)),
                            _StatChip(label: 'Net WPM', value: netWpm.toStringAsFixed(1)),
                            _StatChip(label: 'Accuracy', value: '${accuracy.toStringAsFixed(1)}%'),
                            _StatChip(label: 'Mistakes', value: '$_totalMistakes'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Highlighted Reference Passage
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              current.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 15, height: 1.6),
                                children: _buildHighlightedSpans(
                                  current.content,
                                  _inputCtrl.text,
                                  context,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_submittedResult != null)
                      Card(
                        color: AppColors.success.withValues(alpha: 0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Text(
                                'Test Completed!',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Net Speed: ${_submittedResult!.netWpm} WPM • Gross: ${_submittedResult!.grossWpm} WPM • Accuracy: ${_submittedResult!.accuracy}%',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: () => _resetSession(),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Practice Again'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      TextField(
                        controller: _inputCtrl,
                        maxLines: 4,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: const InputDecoration(
                          labelText: 'Start typing here (Timer starts automatically)',
                          alignLabelWithHint: true,
                        ),
                        onChanged: (txt) => _onTextChanged(txt, current),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _resetSession(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Reset'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _startedAt == null || _submitting
                                  ? null
                                  : () => _submitTest(current, completedParagraph: false),
                              icon: const Icon(Icons.check_rounded),
                              label: Text(_submitting ? 'Saving...' : 'Submit Test'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              },
            ),

            // Tab 2: History
            historyAsync.when(
              loading: () => const LoadingView(message: 'Loading typing history...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(typingResultsProvider),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const EmptyView(
                    icon: Icons.history_rounded,
                    title: 'No typing attempts yet',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (_, idx) {
                    final r = items[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: Text(
                            r.netWpm.toStringAsFixed(0),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          r.paragraphTitle.isNotEmpty ? r.paragraphTitle : 'Typing Test',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${r.language.toUpperCase()} • ${r.durationMinutes} min • Accuracy ${r.accuracy}% • Mistakes: ${r.totalMistakes}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
