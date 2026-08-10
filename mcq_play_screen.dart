import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/mcq_item.dart';
import '../services/api_client.dart';
import '../theme.dart';

class McqPlayScreen extends StatefulWidget {
  final String? subject;
  final String? category;
  const McqPlayScreen({super.key, required this.subject, required this.category});

  @override
  State<McqPlayScreen> createState() => _McqPlayScreenState();
}

class _McqPlayScreenState extends State<McqPlayScreen> {
  bool _loading = true;
  bool _error = false;
  bool _someLocked = false;
  List<McqItem> _items = [];
  int _index = 0;
  int _correctCount = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final data = await api.get('mcq_questions', {
        if (widget.subject != null) 'subject': widget.subject!,
        if (widget.category != null) 'category': widget.category!,
        'limit': '15',
      });
      setState(() {
        _items = (data['items'] as List).map((e) => McqItem.fromJson(e)).toList();
        _someLocked = data['some_locked'] == true;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  Future<void> _answer(McqItem item, String option) async {
    if (item.selected != null || _submitting) return;
    setState(() => _submitting = true);
    final api = context.read<ApiClient>();
    try {
      final res = await api.post('mcq_submit', {'id': item.id, 'selected': option});
      setState(() {
        item.selected = option;
        item.correct = res['correct'] == true;
        item.correctOption = res['correct_option'];
        item.explanation = res['explanation'];
        if (item.correct == true) _correctCount++;
        _submitting = false;
      });
    } catch (_) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not submit — check your connection.')));
      }
    }
  }

  void _next() {
    if (_index < _items.length - 1) {
      setState(() => _index++);
    } else {
      _showResult();
    }
  }

  void _showResult() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 48),
            const SizedBox(height: 12),
            Text('$_correctCount / ${_items.length} correct', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text('Nice work — keep practicing to build speed.', style: TextStyle(color: AppColors.textDim)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category ?? widget.subject ?? 'Mixed Practice')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
          : _error
              ? Center(child: TextButton(onPressed: _load, child: const Text('Failed to load — tap to retry')))
              : _items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _someLocked
                              ? 'These questions need a higher plan. Upgrade on the website to unlock them.'
                              : 'No questions here yet.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textDim),
                        ),
                      ),
                    )
                  : _quizBody(),
    );
  }

  Widget _quizBody() {
    final item = _items[_index];
    return Column(
      children: [
        LinearProgressIndicator(
          value: (_index + 1) / _items.length,
          color: AppColors.gold,
          backgroundColor: AppColors.border,
          minHeight: 4,
        ),
        Expanded(
          child: ListView(
            key: ValueKey(item.id),
            padding: const EdgeInsets.all(20),
            children: [
              Text('Question ${_index + 1} of ${_items.length}', style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
              const SizedBox(height: 8),
              Text(item.question, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              ...['a', 'b', 'c', 'd'].map((opt) => _optionTile(item, opt)),
              if (item.selected != null && (item.explanation ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Explanation', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(item.explanation!, style: const TextStyle(color: AppColors.textDim, height: 1.5)),
                    ],
                  ),
                ).animate().fadeIn(),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: item.selected == null ? null : _next,
              child: Text(_index == _items.length - 1 ? 'Finish' : 'Next question'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _optionTile(McqItem item, String opt) {
    final label = item.options[opt] ?? '';
    final isSelected = item.selected == opt;
    final isCorrectOpt = item.correctOption == opt;
    final answered = item.selected != null;

    Color bg = Colors.white;
    Color border = AppColors.border;
    if (answered) {
      if (isCorrectOpt) {
        bg = AppColors.success.withValues(alpha: 0.1);
        border = AppColors.success;
      } else if (isSelected) {
        bg = AppColors.danger.withValues(alpha: 0.08);
        border = AppColors.danger;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => _answer(item, opt),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
          child: Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: answered && isCorrectOpt
                    ? AppColors.success
                    : (answered && isSelected ? AppColors.danger : AppColors.bg),
                child: Text(
                  opt.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: (answered && (isCorrectOpt || isSelected)) ? Colors.white : AppColors.textDim,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label)),
              if (answered && isCorrectOpt) const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
              if (answered && isSelected && !isCorrectOpt) const Icon(Icons.cancel_rounded, color: AppColors.danger, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
