import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/tool_item.dart';
import '../services/api_client.dart';
import '../services/auth_provider.dart';
import '../theme.dart';
import '../widgets/shimmer_box.dart';
import 'pomodoro_screen.dart';
import 'webview_screen.dart';
import 'login_screen.dart';

IconData _iconFor(String key) {
  switch (key) {
    case 'timer':
      return Icons.timer_rounded;
    case 'history':
      return Icons.history_rounded;
    case 'medication':
      return Icons.medication_rounded;
    case 'forum':
      return Icons.forum_rounded;
    default:
      return Icons.build_rounded;
  }
}

class ToolsTab extends StatefulWidget {
  const ToolsTab({super.key});

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

class _ToolsTabState extends State<ToolsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _loading = true;
  bool _error = false;
  List<ToolItem> _tools = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final data = await api.get('tools');
      setState(() {
        _tools = (data['items'] as List).map((e) => ToolItem.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  void _open(ToolItem tool) {
    final auth = context.read<AuthProvider>();
    if (tool.requiresLogin && !auth.isLoggedIn) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }
    if (tool.kind == 'native_pomodoro') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PomodoroScreen()));
      return;
    }
    if (tool.url != null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => WebViewScreen(url: tool.url!, title: tool.title)));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const ShimmerList();
    if (_error) {
      return Center(child: TextButton(onPressed: _load, child: const Text('Couldn\'t load tools — tap to retry')));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Text('Tools', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Everything besides videos, notes & MCQs.', style: TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 16),
          ..._tools.asMap().entries.map((e) => _toolCard(e.value, e.key)),
        ],
      ),
    );
  }

  Widget _toolCard(ToolItem tool, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _open(tool),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(gradient: AppColors.goldGradient, borderRadius: BorderRadius.circular(14)),
                  child: Icon(_iconFor(tool.icon), color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tool.title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(tool.subtitle, style: const TextStyle(color: AppColors.textDim, fontSize: 12.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.textDim),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: (40 * index).ms).fadeIn(duration: 260.ms).slideY(begin: 0.08, end: 0);
  }
}
