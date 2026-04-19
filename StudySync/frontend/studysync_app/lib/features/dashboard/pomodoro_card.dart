import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/responsive.dart';
import '../../core/theme/theme_controller.dart';

class PomodoroCard extends StatefulWidget {
  const PomodoroCard({super.key});

  @override
  State<PomodoroCard> createState() => _PomodoroCardState();
}

enum _PomodoroPhase { study, breakTime }

class _PomodoroCardState extends State<PomodoroCard> {
  static const _studyMinutesKey = 'pomodoro_study_minutes';
  static const _breakMinutesKey = 'pomodoro_break_minutes';

  final _studyController = TextEditingController(text: '25');
  final _breakController = TextEditingController(text: '5');

  Timer? _timer;
  _PomodoroPhase _phase = _PomodoroPhase.study;
  int _studyMinutes = 25;
  int _breakMinutes = 5;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _studyController.dispose();
    _breakController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final studyMinutes = prefs.getInt(_studyMinutesKey) ?? 25;
    final breakMinutes = prefs.getInt(_breakMinutesKey) ?? 5;

    if (!mounted) {
      return;
    }

    setState(() {
      _studyMinutes = studyMinutes;
      _breakMinutes = breakMinutes;
      _studyController.text = studyMinutes.toString();
      _breakController.text = breakMinutes.toString();
      _remainingSeconds = studyMinutes * 60;
      _loaded = true;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_studyMinutesKey, _studyMinutes);
    await prefs.setInt(_breakMinutesKey, _breakMinutes);
  }

  void _applyDurations() {
    final study = int.tryParse(_studyController.text.trim());
    final breakTime = int.tryParse(_breakController.text.trim());

    if (study == null || breakTime == null || study <= 0 || breakTime <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid study and break times in minutes.'),
        ),
      );
      return;
    }

    setState(() {
      _studyMinutes = study;
      _breakMinutes = breakTime;
      _phase = _PomodoroPhase.study;
      _remainingSeconds = _studyMinutes * 60;
      _running = false;
    });
    _timer?.cancel();
    _saveSettings();
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds -= 1);
        return;
      }

      final nextPhase = _phase == _PomodoroPhase.study
          ? _PomodoroPhase.breakTime
          : _PomodoroPhase.study;
      final nextSeconds =
          (nextPhase == _PomodoroPhase.study ? _studyMinutes : _breakMinutes) *
          60;

      setState(() {
        _phase = nextPhase;
        _remainingSeconds = nextSeconds;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextPhase == _PomodoroPhase.study
                ? 'Break finished. Back to study.'
                : 'Study session finished. Time for a break.',
          ),
        ),
      );
    });

    setState(() => _running = true);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _phase = _PomodoroPhase.study;
      _remainingSeconds = _studyMinutes * 60;
    });
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final isStudy = _phase == _PomodoroPhase.study;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, color: colors.accent),
                const SizedBox(width: 10),
                Text(
                  'Pomodoro Timer',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isStudy ? 'Study session running' : 'Break session running',
              style: TextStyle(color: colors.textSecondary),
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Text(
                    isStudy ? 'Study Time' : 'Break Time',
                    style: TextStyle(fontSize: 16, color: colors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _loaded ? _formatTime(_remainingSeconds) : '--:--',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: Responsive.isCompactWidth(context)
                      ? double.infinity
                      : 160,
                  child: TextField(
                    controller: _studyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Study minutes',
                    ),
                  ),
                ),
                SizedBox(
                  width: Responsive.isCompactWidth(context)
                      ? double.infinity
                      : 160,
                  child: TextField(
                    controller: _breakController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Break minutes',
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: _applyDurations,
                  child: const Text('Apply'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: _loaded ? _toggleTimer : null,
                  icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                  label: Text(_running ? 'Pause' : 'Start'),
                ),
                OutlinedButton.icon(
                  onPressed: _loaded ? _resetTimer : null,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
