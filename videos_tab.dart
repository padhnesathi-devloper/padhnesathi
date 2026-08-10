import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/content_item.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/content_card.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/subject_filter_bar.dart';
import 'content_detail_screen.dart';

class VideosTab extends StatefulWidget {
  const VideosTab({super.key});

  @override
  State<VideosTab> createState() => _VideosTabState();
}

class _VideosTabState extends State<VideosTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<String> _subjects = [];
  String? _subject;
  List<ContentItem> _items = [];
  bool _loading = true;
  bool _error = false;
  int _page = 1;
  bool _hasMore = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    final api = context.read<ApiClient>();
    if (reset) {
      setState(() {
        _loading = true;
        _error = false;
        _page = 1;
        _items = [];
        _hasMore = true;
      });
    }
    try {
      if (reset || _subjects.isEmpty) {
        final subj = await api.get('subjects', {'table': 'contents'});
        _subjects = List<String>.from(subj['subjects'] ?? []);
      }
      final data = await api.get('content_list', {
        'type': 'video',
        'page': '$_page',
        if (_subject != null) 'subject': _subject!,
        if (_searchCtrl.text.trim().isNotEmpty) 'q': _searchCtrl.text.trim(),
      });
      final newItems = (data['items'] as List).map((e) => ContentItem.fromJson(e)).toList();
      setState(() {
        _items = reset ? newItems : [..._items, ...newItems];
        _hasMore = data['has_more'] == true;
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _searchCtrl,
            onSubmitted: (_) => _load(reset: true),
            decoration: InputDecoration(
              hintText: 'Search video lectures…',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textDim),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        if (_subjects.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SubjectFilterBar(
              items: _subjects,
              selected: _subject,
              onSelect: (s) {
                setState(() => _subject = s);
                _load(reset: true);
              },
            ),
          ),
        Expanded(child: _body()),
      ],
    );
  }

  Widget _body() {
    if (_loading && _items.isEmpty) return const ShimmerList();
    if (_error && _items.isEmpty) {
      return _emptyState('Couldn\'t reach the server', 'Pull down to try again.');
    }
    if (_items.isEmpty) {
      return _emptyState('No videos yet', 'New lectures will show up here as soon as they\'re uploaded.');
    }
    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels > n.metrics.maxScrollExtent - 300 && _hasMore && !_loading) {
            _page++;
            _load();
          }
          return false;
        },
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: _items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final item = _items[i];
            return ContentCard(
              item: item,
              index: i,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ContentDetailScreen(id: item.id, listItem: item)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return ListView(
      padding: const EdgeInsets.only(top: 80),
      children: [
        const Icon(Icons.play_circle_outline_rounded, size: 56, color: AppColors.textDim),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim)),
      ],
    );
  }
}
