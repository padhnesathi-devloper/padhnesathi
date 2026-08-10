import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../theme.dart';
import 'videos_tab.dart';
import 'notes_tab.dart';
import 'mcq_tab.dart';
import 'tools_tab.dart';
import 'login_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _titles = ['Videos', 'Notes', 'MCQ Practice', 'Tools'];

  final _pages = const [
    VideosTab(),
    NotesTab(),
    McqTab(),
    ToolsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ShaderMask(
              shaderCallback: (r) => AppColors.goldGradient.createShader(r),
              child: const Text(
                'PadhneSathi',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
              ),
            ),
          ],
        ),
        actions: [
          if (!auth.restoring)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  if (auth.isLoggedIn) {
                    _showProfileSheet(context, auth);
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.bg,
                  backgroundImage:
                      auth.user?.avatar != null ? NetworkImage(auth.user!.avatar!) : null,
                  child: auth.user?.avatar == null
                      ? const Icon(Icons.person_outline_rounded, color: AppColors.textDim, size: 20)
                      : null,
                ),
              ),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: GNav(
            selectedIndex: _index,
            onTabChange: (i) => setState(() => _index = i),
            gap: 6,
            color: AppColors.textDim,
            activeColor: Colors.white,
            tabActiveBorder: Border.all(color: AppColors.ink),
            tabBackgroundColor: AppColors.ink,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            duration: const Duration(milliseconds: 300),
            tabs: const [
              GButton(icon: Icons.play_circle_outline_rounded, text: 'Videos'),
              GButton(icon: Icons.menu_book_rounded, text: 'Notes'),
              GButton(icon: Icons.quiz_rounded, text: 'MCQ'),
              GButton(icon: Icons.grid_view_rounded, text: 'Tools'),
            ],
          ),
        ),
      ),
    );
  }

  void _showProfileSheet(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(auth.user?.name ?? '', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(auth.user?.email ?? '', style: const TextStyle(color: AppColors.textDim)),
            const SizedBox(height: 8),
            Chip(label: Text('${auth.user?.tier.toUpperCase()} plan')),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  auth.logout();
                  Navigator.pop(context);
                },
                child: const Text('Log out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
