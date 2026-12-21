

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AgentResponse {
  final String replyText;
  final List<String> commands;

  AgentResponse({
    required this.replyText,
    required this.commands,
  });
}

class AgentService {
  static const String modelName = 'gemini-3.5-flash-lite';

  static const String endpointUrl =
      'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions';

  static const String historyStorageKey = 'chat_history';

  static const String _apiKey =
  String.fromEnvironment('GEMINI_API_KEY');

  static const int _maxHistoryMessages = 20;

  static const String _systemPrompt = '''
You are Focus Coach, a friendly AI study assistant.

You help students manage their focus sessions and study time.

You can control the Focus Coach app using these commands:

1. START_TIMER=minutes:subject
   Example: START_TIMER=25:Math

2. STOP_TIMER
   Pauses the running timer.

3. COLOR=PURPLE
   Changes the app theme.
   Allowed colors: BLUE, GREEN, PURPLE, YELLOW, WHITE.

4. ADD_SESSION=title
   Adds a completed study session.

5. SHOW_STATS
   Opens the study statistics screen.

IMPORTANT RULES:
- Only generate commands when the user explicitly requests an app action.
- Never invent commands.
- Use only the exact commands listed above.
- Commands must be valid and complete.
- Keep the reply friendly and concise.
- Do not claim that an action was completed unless you provide its command.
- Return valid JSON only.
- Do not use Markdown code fences.

Your response must follow this exact JSON structure:

{
  "replyText": "Your message to the user",
  "commands": ["COMMAND_HERE"]
}

If no command is needed, return an empty commands list.
''';

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(historyStorageKey);
  }

  Future<List<Map<String, String>>> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final savedHistory = prefs.getString(historyStorageKey);

    if (savedHistory == null) {
      return [];
    }

    try {
      final decoded = jsonDecode(savedHistory);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) => {
          'role': item['role'].toString(),
          'content': item['content'].toString(),
        },
      )
          .where(
            (item) =>
        (item['role'] == 'user' ||
            item['role'] == 'assistant') &&
            item['content']!.isNotEmpty,
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveHistory(
      List<Map<String, String>> history,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      historyStorageKey,
      jsonEncode(history),
    );
  }

  String _extractContent(dynamic content) {
    if (content is String) {
      return content;
    }

    if (content is List) {
      return content
          .whereType<Map>()
          .map((part) => part['text']?.toString() ?? '')
          .join('\n');
    }

    return '';
  }

  Map<String, dynamic> _parseResponse(String content) {
    String cleaned = content.trim();

    cleaned = cleaned
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    try {
      return jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (_) {
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');

      if (start != -1 && end > start) {
        return jsonDecode(
          cleaned.substring(start, end + 1),
        ) as Map<String, dynamic>;
      }

      throw const FormatException(
        'Invalid AI response format.',
      );
    }
  }

  List<String> _validateCommands(dynamic commands) {
    if (commands is! List) {
      return [];
    }

    final validCommands = <String>[];

    for (final item in commands) {
      if (item is! String) continue;

      final command = item.trim();

      if (command == 'STOP_TIMER' ||
          command == 'SHOW_STATS') {
        validCommands.add(command);
      } else if (RegExp(
        r'^START_TIMER=\d+:.+$',
      ).hasMatch(command)) {
        final minutes = int.tryParse(
          command.split('=')[1].split(':')[0],
        );

        if (minutes != null && minutes > 0) {
          validCommands.add(command);
        }
      } else if (RegExp(
        r'^COLOR=(BLUE|GREEN|PURPLE|YELLOW|WHITE)$',
      ).hasMatch(command)) {
        validCommands.add(command);
      } else if (command.startsWith('ADD_SESSION=') &&
          command.substring('ADD_SESSION='.length).trim().isNotEmpty) {
        validCommands.add(command);
      }
    }

    return validCommands;
  }

  Future<AgentResponse> sendPrompt(String userPrompt) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Gemini API key is missing. '
            'Run the app using --dart-define-from-file=secrets.json',
      );
    }

    if (userPrompt.trim().isEmpty) {
      throw ArgumentError('Prompt cannot be empty.');
    }

    final history = await _loadHistory();

    final updatedHistory = [
      ...history,
      {
        'role': 'user',
        'content': userPrompt.trim(),
      },
    ];

    final messages = [
      {
        'role': 'system',
        'content': _systemPrompt,
      },
      ...updatedHistory,
    ];

    final response = await http
        .post(
      Uri.parse(endpointUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': modelName,
        'messages': messages,
      }),
    )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini API error (${response.statusCode}): '
            '${response.body}',
      );
    }

    final responseData =
    jsonDecode(response.body) as Map<String, dynamic>;

    final choices = responseData['choices'] as List?;

    if (choices == null || choices.isEmpty) {
      throw Exception('Gemini returned an empty response.');
    }

    final message =
    choices.first['message'] as Map<String, dynamic>;

    final content = _extractContent(message['content']);

    if (content.isEmpty) {
      throw Exception('Gemini returned empty message content.');
    }

    final parsed = _parseResponse(content);

    final replyText =
        parsed['replyText']?.toString().trim() ?? '';

    if (replyText.isEmpty) {
      throw Exception('AI reply is empty.');
    }

    final commands = _validateCommands(
      parsed['commands'],
    );

    updatedHistory.add({
      'role': 'assistant',
      'content': content,
    });

    if (updatedHistory.length > _maxHistoryMessages) {
      updatedHistory.removeRange(
        0,
        updatedHistory.length - _maxHistoryMessages,
      );
    }

    await _saveHistory(updatedHistory);

    return AgentResponse(
      replyText: replyText,
      commands: commands,
    );
  }
}
