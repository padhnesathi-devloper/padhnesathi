import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/shimmer_box.dart';
import 'mcq_play_screen.dart';

class McqTab extends StatefulWidget {
  const McqTab({super.key});

  @override
  State<McqTab> createState() => _McqTabState();
}

class _McqTabState extends State<McqTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _loading = true;
  bool _error = false;
  List<String> _subjects = [];
  Map<String, List<String>> _categories = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final data = await api.get('mcq_subjects');
      final map = <String, List<String>>{};
      (data['categories'] as Map<String, dynamic>).forEach((k, v) {
        map[k] = List<String>.from(v);
      });
      setState(() {
        _subjects = List<String>.from(data['subjects'] ?? []);
        _categories = map;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const ShimmerList();
    if (_error) {
      return Center(
        child: TextButton(onPressed: _load, child: const Text('Couldn\'t load subjects — tap to retry')),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Text('Practice MCQs', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Pick a subject to start a quick quiz.', style: TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 16),
          _startCard(
            title: 'Mixed Practice',
            subtitle: 'Random questions from every subject',
            icon: Icons.shuffle_rounded,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const McqPlayScreen(subject: null, category: null)),
            ),
            index: 0,
          ),
          const SizedBox(height: 20),
          ..._subjects.map((s) {
            final cats = _categories[s] ?? [];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _catChip(s, null, 'All $s'),
                      ...cats.map((c) => _catChip(s, c, c)),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _catChip(String subject, String? category, String label) {
    return ActionChip(
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.border),
      label: Text(label),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => McqPlayScreen(subject: subject, category: category)),
      ),
    );
  }

  Widget _startCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required int index,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.97, 0.97));
  }
}
