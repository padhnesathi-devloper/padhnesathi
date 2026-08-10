class ToolItem {
  final String key;
  final String title;
  final String subtitle;
  final String icon;
  final String kind; // native_pomodoro | webview
  final String? url;
  final bool requiresLogin;

  ToolItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.kind,
    this.url,
    this.requiresLogin = false,
  });

  factory ToolItem.fromJson(Map<String, dynamic> j) => ToolItem(
        key: j['key'] ?? '',
        title: j['title'] ?? '',
        subtitle: j['subtitle'] ?? '',
        icon: j['icon'] ?? 'build',
        kind: j['kind'] ?? 'webview',
        url: j['url'],
        requiresLogin: j['requires_login'] == true,
      );
}
