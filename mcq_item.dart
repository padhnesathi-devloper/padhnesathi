class McqItem {
  final int id;
  final String subject;
  final String category;
  final String question;
  final Map<String, String> options; // a,b,c,d
  final String requiredTier;

  // Filled in locally once the user answers (from mcq_submit response).
  String? selected;
  bool? correct;
  String? correctOption;
  String? explanation;

  McqItem({
    required this.id,
    required this.subject,
    required this.category,
    required this.question,
    required this.options,
    required this.requiredTier,
  });

  factory McqItem.fromJson(Map<String, dynamic> j) => McqItem(
        id: j['id'] as int,
        subject: j['subject'] ?? 'General',
        category: j['category'] ?? 'General',
        question: j['question'] ?? '',
        options: Map<String, String>.from(j['options'] ?? {}),
        requiredTier: j['required_tier'] ?? 'free',
      );
}
