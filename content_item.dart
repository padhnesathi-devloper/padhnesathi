class ContentItem {
  final int id;
  final String type; // video | pdf | article
  final String title;
  final String? description;
  final String subject;
  final String category;
  final String sourceType; // upload | youtube | mp4_url | external_link | pubmed
  final String? thumbUrl;
  final String requiredTier; // free | silver | platinum | star
  final bool isSubarna;
  final bool locked;
  final String createdAt;

  // Only present once fetched via content_detail() and unlocked.
  final String? fileUrl;
  final String? link1;
  final String? link2;
  final String? notesPdfUrl;
  final String? notesImageUrl;
  final String? pubmedUrl;
  final String? specialNotes;

  ContentItem({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    required this.subject,
    required this.category,
    required this.sourceType,
    this.thumbUrl,
    required this.requiredTier,
    required this.isSubarna,
    required this.locked,
    required this.createdAt,
    this.fileUrl,
    this.link1,
    this.link2,
    this.notesPdfUrl,
    this.notesImageUrl,
    this.pubmedUrl,
    this.specialNotes,
  });

  factory ContentItem.fromJson(Map<String, dynamic> j) => ContentItem(
        id: j['id'] as int,
        type: j['type'] ?? 'video',
        title: j['title'] ?? '',
        description: j['description'],
        subject: j['subject'] ?? 'General',
        category: j['category'] ?? 'General',
        sourceType: j['source_type'] ?? 'upload',
        thumbUrl: j['thumb_url'],
        requiredTier: j['required_tier'] ?? 'free',
        isSubarna: j['is_subarna'] == true,
        locked: j['locked'] == true,
        createdAt: j['created_at'] ?? '',
        fileUrl: j['file_url'],
        link1: j['link1'],
        link2: j['link2'],
        notesPdfUrl: j['notes_pdf_url'],
        notesImageUrl: j['notes_image_url'],
        pubmedUrl: j['pubmed_url'],
        specialNotes: j['special_notes'],
      );
}
