import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

enum _Mode { focus, shortBreak, longBreak }

class _PomodoroScreenState extends State<PomodoroScreen> with SingleTickerProviderStateMixin {
  static const _durations = {
    _Mode.focus: 25 * 60,
    _Mode.shortBreak: 5 * 60,
    _Mode.longBreak: 15 * 60,
  };

  _Mode _mode = _Mode.focus;
  late int _remaining = _durations[_mode]!;
  Timer? _timer;
  bool _running = false;
  int _sessionsDone = 0;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _running = false;
          _remaining = 0;
          if (_mode == _Mode.focus) _sessionsDone++;
        });
        _onComplete();
        return;
      }
      setState(() => _remaining--);
    });
  }

  void _onComplete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Time\'s up!'),
        content: Text(_mode == _Mode.focus
            ? 'Great focus session. Take a short break?'
            : 'Break\'s over — ready to focus again?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _switchMode(_mode == _Mode.focus
                  ? (_sessionsDone % 4 == 0 ? _Mode.longBreak : _Mode.shortBreak)
                  : _Mode.focus);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _switchMode(_Mode mode) {
    _timer?.cancel();
    setState(() {
      _mode = mode;
      _remaining = _durations[mode]!;
      _running = false;
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remaining = _durations[_mode]!;
      _running = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeLabel {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final total = _durations[_mode]!;
    final progress = 1 - (_remaining / total);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus Timer')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Row(
                children: [
                  _modeChip('Focus', _Mode.focus),
                  _modeChip('Short Break', _Mode.shortBreak),
                  _modeChip('Long Break', _Mode.longBreak),
                ],
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 400),
                      tween: Tween(begin: 0, end: progress),
                      builder: (context, value, _) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: AppColors.border,
                        valueColor: const AlwaysStoppedAnimation(AppColors.gold),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_timeLabel, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w700, color: AppColors.ink)),
                      const SizedBox(height: 6),
                      Text(
                        _mode == _Mode.focus ? 'Focus session' : 'Break',
                        style: const TextStyle(color: AppColors.textDim),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _reset,
                  icon: const Icon(Icons.replay_rounded),
                  iconSize: 28,
                  color: AppColors.textDim,
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: _toggle,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.goldGradient),
                    child: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 36),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('$_sessionsDone focus sessions completed today', style: const TextStyle(color: AppColors.textDim, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(String label, _Mode mode) {
    final selected = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: selected ? AppColors.ink : Colors.transparent, borderRadius: BorderRadius.circular(11)),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(color: selected ? Colors.white : AppColors.textDim, fontWeight: FontWeight.w600, fontSize: 12.5),
          ),
        ),
      ),
    );
  }
}
