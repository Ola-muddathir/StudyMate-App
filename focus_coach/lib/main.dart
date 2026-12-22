import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'agent_service.dart';
import 'stats_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Focus Coach',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
        ),
        fontFamily: 'Roboto',
      ),
      home: const FocusHomePage(),
    );
  }
}

class FocusHomePage extends StatefulWidget {
  const FocusHomePage({super.key});

  @override
  State<FocusHomePage> createState() => _FocusHomePageState();
}

class _FocusHomePageState extends State<FocusHomePage> {
  // Timer state
  Timer? _timer;

  int _plannedMinutes = 25;
  Duration _remaining = const Duration(minutes: 25);

  bool _isRunning = false;
  String _currentSubject = 'Study Session';

  // Session data
  final List<String> _completedSessions = [];
  int _totalMinutes = 0;

  // Theme
  Color _bgColor = const Color(0xFFFFFFFF);

  // AI Assistant
  final AgentService _agentService = AgentService();
  final TextEditingController _promptController =
  TextEditingController();

  String _assistantReply =
      'Hello! I am your AI study assistant. How can I help you?';

  static const String _sessionsStorageKey = 'completed_sessions';
  static const String _minutesStorageKey = 'total_minutes';

  @override
  void initState() {
    super.initState();
    _loadSavedSessions();
  }

  Future<void> _loadSavedSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSessions = prefs.getStringList(_sessionsStorageKey) ?? [];
    final savedMinutes = prefs.getInt(_minutesStorageKey) ?? 0;

    if (!mounted) return;
    if (_completedSessions.isEmpty && _totalMinutes == 0) {
      setState(() {
        _completedSessions.addAll(savedSessions);
        _totalMinutes = savedMinutes;
      });
    }
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_sessionsStorageKey, _completedSessions);
    await prefs.setInt(_minutesStorageKey, _totalMinutes);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _promptController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = _remaining.inMinutes;
    final seconds = _remaining.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void _startTimer() {
    if (_isRunning) return;

    if (_remaining.inSeconds <= 0) {
      _remaining = Duration(minutes: _plannedMinutes);
    }

    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_remaining.inSeconds <= 1) {
        timer.cancel();

        setState(() {
          _remaining = Duration.zero;
          _isRunning = false;
        });

        _addSession(
          '$_currentSubject ($_plannedMinutes min)',
          minutes: _plannedMinutes,
          showToast: false,
        );

        Fluttertoast.showToast(
          msg: 'Focus session completed & saved!',
        );
      } else {
        setState(() {
          _remaining -= const Duration(seconds: 1);
        });
      }
    });

    Fluttertoast.showToast(msg: 'Focus timer started!');
  }

  void _pauseTimer() {
    _timer?.cancel();

    setState(() {
      _isRunning = false;
    });

    Fluttertoast.showToast(msg: 'Timer paused!');
  }

  void _resetTimer() {
    _timer?.cancel();

    setState(() {
      _isRunning = false;
      _remaining = Duration(minutes: _plannedMinutes);
    });

    Fluttertoast.showToast(msg: 'Timer reset!');
  }

  void _startCustomTimer(int minutes, String subject) {
    if (minutes <= 0) return;

    _timer?.cancel();

    setState(() {
      _plannedMinutes = minutes;
      _remaining = Duration(minutes: minutes);
      _currentSubject =
      subject.trim().isEmpty ? 'Study Session' : subject.trim();
      _isRunning = false;
    });

    _startTimer();
  }

  int _extractMinutesFromTitle(String title) {
    final match = RegExp(
      r'(\d+)\s*(?:min|mins|minute|minutes)\b',
      caseSensitive: false,
    ).firstMatch(title);
    final parsed = match != null ? int.tryParse(match.group(1)!) : null;
    return (parsed != null && parsed > 0) ? parsed : _plannedMinutes;
  }

  void _addSession(String title, {int? minutes, bool showToast = true}) {
    final sessionTitle = title.trim();

    if (sessionTitle.isEmpty) return;

    final sessionMinutes = minutes ?? _extractMinutesFromTitle(sessionTitle);

    setState(() {
      _completedSessions.add(sessionTitle);
      _totalMinutes += sessionMinutes;
    });

    unawaited(_saveSessions());

    if (showToast) {
      Fluttertoast.showToast(msg: 'Study session saved!');
    }
  }

  Color _getThemeColor(String colorName) {
    switch (colorName.toUpperCase()) {
      case 'BLUE':
        return const Color(0xFFE3F2FD);
      case 'GREEN':
        return const Color(0xFFE8F5E9);
      case 'PURPLE':
        return const Color(0xFFF3E8FF);
      case 'YELLOW':
        return const Color(0xFFFFF8E1);
      case 'WHITE':
        return Colors.white;
      default:
        return const Color(0xFFFFFFFF);
    }
  }

  Future<void> _openStats() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatsScreen(
          sessions: _completedSessions,
          totalMinutes: _totalMinutes,
        ),
      ),
    );
  }

  // Execute commands returned by Member 4's AgentService.
  Future<void> _executeCommand(String command) async {
    if (command.startsWith('START_TIMER=')) {
      final value = command.substring('START_TIMER='.length);
      final separator = value.indexOf(':');

      if (separator == -1) return;

      final minutes = int.tryParse(
        value.substring(0, separator).trim(),
      );

      final subject = value.substring(separator + 1).trim();

      if (minutes != null && minutes > 0) {
        _startCustomTimer(minutes, subject);
      }
    } else if (command == 'STOP_TIMER') {
      _pauseTimer();
    } else if (command.startsWith('COLOR=')) {
      final colorName = command.substring('COLOR='.length).trim();

      setState(() {
        _bgColor = _getThemeColor(colorName);
      });

      Fluttertoast.showToast(msg: 'Theme color updated!');
    } else if (command.startsWith('ADD_SESSION=')) {
      final title = command.substring('ADD_SESSION='.length);
      _addSession(title);
    } else if (command == 'SHOW_STATS') {
      await _openStats();
    }
  }

  Future<void> _sendPrompt() async {
    final prompt = _promptController.text.trim();

    if (prompt.isEmpty) return;

    _promptController.clear();

    setState(() {
      _assistantReply = 'Thinking...';
    });

    try {
      final response = await _agentService.sendPrompt(prompt);

      if (!mounted) return;

      setState(() {
        _assistantReply = response.replyText;
      });

      for (final command in response.commands) {
        if (!mounted) return;
        await _executeCommand(command);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _assistantReply =
        'AI service is not ready yet. Please try again later.';
      });

      Fluttertoast.showToast(
        msg: 'Could not connect to AI service.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _plannedMinutes > 0
        ? _remaining.inSeconds / (_plannedMinutes * 60)
        : 0.0;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.psychology_alt_rounded,
              color: Color(0xFF8B5CF6),
              size: 30,
            ),
            SizedBox(width: 10),
            Text(
              'Focus Coach',
              style: TextStyle(
                color: Color(0xFF302344),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _openStats,
            icon: const Icon(
              Icons.bar_chart_rounded,
              color: Color(0xFF8B5CF6),
            ),
            tooltip: 'Study Summary',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Hello, Student! 👋',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF302344),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Stay focused and achieve your goals.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF796B89),
              ),
            ),

            const SizedBox(height: 25),

            // Pomodoro Timer Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6)
                        .withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'FOCUS SESSION',
                    style: TextStyle(
                      color: Color(0xFF6D28D9),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentSubject,
                    style: const TextStyle(
                      color: Color(0xFF302344),
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: 205,
                    height: 205,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            strokeWidth: 10,
                            backgroundColor: const Color(0xFFE9E1F5),
                            valueColor:
                            const AlwaysStoppedAnimation<Color>(
                              Color(0xFF8B5CF6),
                            ),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _formattedTime,
                              style: const TextStyle(
                                fontSize: 43,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF302344),
                              ),
                            ),
                            Text(
                              _isRunning ? 'Stay focused' : 'Ready to focus?',
                              style: const TextStyle(
                                color: Color(0xFF796B89),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isRunning ? _pauseTimer : _startTimer,
                        icon: Icon(
                          _isRunning ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(_isRunning ? 'Pause' : 'Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B5CF6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8B5CF6),
                          side: const BorderSide(
                            color: Color(0xFF8B5CF6),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Study statistics
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.check_circle_outline,
                    title: 'Sessions',
                    value: '${_completedSessions.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.access_time,
                    title: 'Minutes',
                    value: '$_totalMinutes',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Study Sessions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Study Sessions',
                  style: TextStyle(
                    color: Color(0xFF302344),
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_completedSessions.length} completed',
                  style: const TextStyle(
                    color: Color(0xFF796B89),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_completedSessions.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 38,
                      color: Color(0xFFA78BFA),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No study sessions yet',
                      style: TextStyle(
                        color: Color(0xFF796B89),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your completed sessions will appear here.',
                      style: TextStyle(
                        color: Color(0xFF9A8EAA),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _completedSessions.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFEDE5FF),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: Color(0xFF8B5CF6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _completedSessions[index],
                            style: const TextStyle(
                              color: Color(0xFF302344),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.check_circle,
                          color: Color(0xFF6D28D9),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 28),

            // AI Assistant
            const Text(
              'AI Study Assistant',
              style: TextStyle(
                color: Color(0xFF302344),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.smart_toy_rounded,
                        color: Color(0xFF8B5CF6),
                        size: 25,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Your AI Coach',
                        style: TextStyle(
                          color: Color(0xFF302344),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _assistantReply,
                    style: const TextStyle(
                      color: Color(0xFF62566F),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _promptController,
                    decoration: InputDecoration(
                      hintText: 'Ask your AI coach...',
                      filled: true,
                      fillColor: const Color(0xFFF7F5FC),
                      suffixIcon: IconButton(
                        onPressed: _sendPrompt,
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Color(0xFF8B5CF6),
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendPrompt(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Summary button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _openStats,
                icon: const Icon(Icons.bar_chart_rounded),
                label: const Text('View Study Summary'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B5CF6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF8B5CF6),
            size: 27,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF302344),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF796B89),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}