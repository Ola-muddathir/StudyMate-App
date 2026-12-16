class AgentResponse {
  final String replyText;
  final List<String> commands;

  AgentResponse({required this.replyText, required this.commands});
}

class AgentService {
  static const String modelName = 'gemini-3.5-flash-lite';

  static const String endpointUrl =
      'https://generativelanguage.googleapis.com/v1beta/openai/chat/completions';

  static const String historyStorageKey = 'chat_history';

  Future<void> clearHistory() async {
    throw UnimplementedError('History clearing is not implemented yet.');
  }

  Future<AgentResponse> sendPrompt(String userPrompt) async {
    throw UnimplementedError('Gemini integration is not implemented yet.');
  }
}
