import 'package:material_ui/material_ui.dart';

class StatsScreen extends StatelessWidget {
  final List<String> sessions;
  final int totalMinutes;

  const StatsScreen({
    super.key,
    required this.sessions,
    required this.totalMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Statistics')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
      ),
    );
  }
}
