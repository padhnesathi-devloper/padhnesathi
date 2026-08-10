import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/content_item.dart';
import '../theme.dart';

IconData iconForType(String type) {
  switch (type) {
    case 'video':
      return Icons.play_circle_fill_rounded;
    case 'pdf':
      return Icons.picture_as_pdf_rounded;
    case 'article':
      return Icons.article_rounded;
    default:
      return Icons.insert_drive_file_rounded;
  }
}

class ContentCard extends StatelessWidget {
  final ContentItem item;
  final VoidCallback onTap;
  final int index;

  const ContentCard({super.key, required this.item, required this.onTap, this.index = 0});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _thumb(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.subject,
                            style: const TextStyle(fontSize: 11, color: AppColors.textDim, fontWeight: FontWeight.w500),
                          ),
                        ),
                        if (item.isSubarna) ...[
                          const SizedBox(width: 6),
                          const Text('🌟', style: TextStyle(fontSize: 12)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.category,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textDim),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: (30 * index).ms)
        .fadeIn(duration: 260.ms)
        .slideY(begin: 0.08, end: 0, curve: Curves.easeOut, duration: 260.ms);
  }

  Widget _thumb() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 78,
            height: 78,
            child: item.thumbUrl != null
                ? CachedNetworkImage(
                    imageUrl: item.thumbUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _fallbackThumb(),
                    placeholder: (_, __) => Container(color: AppColors.bg),
                  )
                : _fallbackThumb(),
          ),
        ),
        if (item.locked)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.black.withValues(alpha: 0.45),
                child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallbackThumb() {
    return Container(
      color: AppColors.bg,
      child: Icon(iconForType(item.type), color: AppColors.gold, size: 30),
    );
  }
}
