import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../config.dart';
import '../models/content_item.dart';
import '../services/api_client.dart';
import '../theme.dart';
import '../widgets/content_card.dart';

class ContentDetailScreen extends StatefulWidget {
  final int id;
  final ContentItem listItem;
  const ContentDetailScreen({super.key, required this.id, required this.listItem});

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen> {
  ContentItem? _item;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<ApiClient>();
    try {
      final data = await api.get('content_detail', {'id': '${widget.id}'});
      setState(() {
        _item = ContentItem.fromJson(data);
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.listItem.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
          : _error
              ? const Center(child: Text('Couldn\'t load this. Pull back and try again.'))
              : _item!.locked
                  ? _lockedView(_item!)
                  : _unlockedView(_item!),
    );
  }

  Widget _lockedView(ContentItem item) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppColors.bg, shape: BoxShape.circle),
              child: const Icon(Icons.lock_rounded, size: 36, color: AppColors.gold),
            ),
            const SizedBox(height: 20),
            Text(item.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'This is part of the ${item.requiredTier.toUpperCase()} plan. Upgrade on the website to unlock it.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textDim),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => launchUrl(Uri.parse('${AppConfig.siteBaseUrl}/dashboard.php?tab=library'), mode: LaunchMode.externalApplication),
              child: const Text('View Plans'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _unlockedView(ContentItem item) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _viewer(item),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(20)),
                    child: Text(item.subject, style: const TextStyle(fontSize: 12, color: AppColors.textDim)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(20)),
                    child: Text(item.category, style: const TextStyle(fontSize: 12, color: AppColors.textDim)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(item.title, style: Theme.of(context).textTheme.titleLarge),
              if ((item.description ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(item.description!, style: const TextStyle(color: AppColors.textDim, height: 1.5)),
              ],
              if ((item.specialNotes ?? '').isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Special Notes', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(item.specialNotes!, style: const TextStyle(color: AppColors.textDim, height: 1.5)),
                    ],
                  ),
                ),
              ],
              if (item.notesPdfUrl != null || item.link1 != null || item.link2 != null) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (item.notesPdfUrl != null)
                      _linkChip('Companion Notes', item.notesPdfUrl!),
                    if (item.link1 != null) _linkChip('Link 1', item.link1!),
                    if (item.link2 != null) _linkChip('Link 2', item.link2!),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _linkChip(String label, String url) {
    return ActionChip(
      avatar: const Icon(Icons.open_in_new_rounded, size: 16),
      label: Text(label),
      onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }

  Widget _viewer(ContentItem item) {
    if (item.type == 'video') {
      if (item.sourceType == 'youtube' && item.fileUrl != null) {
        final videoId = YoutubePlayer.convertUrlToId(item.fileUrl!);
        if (videoId != null) {
          return AspectRatio(
            aspectRatio: 16 / 9,
            child: YoutubePlayer(
              controller: YoutubePlayerController(
                initialVideoId: videoId,
                flags: const YoutubePlayerFlags(autoPlay: false),
              ),
            ),
          );
        }
      }
      if (item.fileUrl != null) {
        return _Mp4Player(url: item.fileUrl!);
      }
    }
    if (item.type == 'pdf' && item.fileUrl != null) {
      return _PdfFrame(url: item.fileUrl!);
    }
    if (item.type == 'article') {
      final url = item.pubmedUrl ?? item.fileUrl;
      if (url != null) return _PdfFrame(url: url);
    }
    return const SizedBox(
      height: 160,
      child: Center(child: Text('No preview available for this item.', style: TextStyle(color: AppColors.textDim))),
    );
  }
}

/// Plays a direct MP4 / uploaded video URL.
class _Mp4Player extends StatefulWidget {
  final String url;
  const _Mp4Player({required this.url});

  @override
  State<_Mp4Player> createState() => _Mp4PlayerState();
}

class _Mp4PlayerState extends State<_Mp4Player> {
  late VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() => _ready = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(color: Colors.black12, child: Center(child: CircularProgressIndicator(color: AppColors.gold))),
      );
    }
    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio == 0 ? 16 / 9 : _controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          VideoPlayer(_controller),
          VideoProgressIndicator(_controller, allowScrubbing: true),
          Positioned(
            child: IconButton(
              iconSize: 54,
              color: Colors.white,
              icon: Icon(_controller.value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill),
              onPressed: () => setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              }),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders a PDF or article link via Google's PDF/document viewer inside a WebView —
/// avoids bundling a separate native PDF engine while staying reliable on-device.
class _PdfFrame extends StatefulWidget {
  final String url;
  const _PdfFrame({required this.url});

  @override
  State<_PdfFrame> createState() => _PdfFrameState();
}

class _PdfFrameState extends State<_PdfFrame> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final isPdf = widget.url.toLowerCase().contains('.pdf');
    final target = isPdf
        ? 'https://docs.google.com/viewer?url=${Uri.encodeComponent(widget.url)}&embedded=true'
        : widget.url;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => setState(() => _loading = false)))
      ..loadRequest(Uri.parse(target));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 480,
      child: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading) const Center(child: CircularProgressIndicator(color: AppColors.gold)),
        ],
      ),
    );
  }
}
