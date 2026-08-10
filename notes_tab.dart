import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/content_item.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/content_card.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/subject_filter_bar.dart';
import 'content_detail_screen.dart';

class NotesTab extends StatefulWidget {
  const NotesTab({super.key});

  @override
  State<NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<NotesTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String _type = 'pdf'; // pdf | article
  List<String> _subjects = [];
  String? _subject;
  List<ContentItem> _items = [];
  bool _loading = true;
  bool _error = false;
  int _page = 1;
  bool _hasMore = true;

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
      final subj = await api.get('subjects', {'table': 'contents'});
      _subjects = List<String>.from(subj['subjects'] ?? []);
      final data = await api.get('content_list', {
        'type': _type,
        'page': '$_page',
        if (_subject != null) 'subject': _subject!,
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
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                _segment('pdf', 'PDF Notes', Icons.picture_as_pdf_rounded),
                _segment('article', 'Articles', Icons.article_rounded),
              ],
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

  Widget _segment(String value, String label, IconData icon) {
    final selected = _type == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_type == value) return;
          setState(() => _type = value);
          _load(reset: true);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: selected ? Colors.white : AppColors.textDim),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.textDim, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading && _items.isEmpty) return const ShimmerList();
    if (_error && _items.isEmpty) {
      return _emptyState('Couldn\'t reach the server', 'Pull down to try again.');
    }
    if (_items.isEmpty) {
      return _emptyState('Nothing here yet', 'New notes will appear as soon as they\'re added.');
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
        const Icon(Icons.menu_book_outlined, size: 56, color: AppColors.textDim),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textDim)),
      ],
    );
  }
}
