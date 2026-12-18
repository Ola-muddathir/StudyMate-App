import 'package:material_ui/material_ui.dart';

class StatsScreen extends StatelessWidget {
  final List<String> sessions;
  final int totalMinutes;

  const StatsScreen({
    super.key,
    required this.sessions,
    required this.totalMinutes,
  });

  String _formatTotal() {
    final minutes = totalMinutes < 0 ? 0 : totalMinutes;

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) {
      return '$remainingMinutes min';
    }

    if (remainingMinutes == 0) {
      return '$hours h';
    }

    return '$hours h $remainingMinutes min';
  }

  @override
  Widget build(BuildContext context) {

    const primaryColor = Color(0xFF8B5CF6);
    const darkTextColor = Color(0xFF302344);
    const secondaryTextColor = Color(0xFF796B89);
    const lightPurple = Color(0xFFF7F5FC);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Study Summary',
          style: TextStyle(
            color: darkTextColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(
          color: primaryColor,
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              // Summary Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.15),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),

                child: Column(
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 35,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Your Study Progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      _formatTotal(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 35,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Total Study Time',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.check_circle_outline,
                      title: 'Sessions',
                      value: '${sessions.length}',
                      backgroundColor: lightPurple,
                      primaryColor: primaryColor,
                      darkTextColor: darkTextColor,
                      secondaryTextColor: secondaryTextColor,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.access_time_rounded,
                      title: 'Minutes',
                      value: '${totalMinutes < 0 ? 0 : totalMinutes}',
                      backgroundColor: lightPurple,
                      primaryColor: primaryColor,
                      darkTextColor: darkTextColor,
                      secondaryTextColor: secondaryTextColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Completed Sessions Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Completed Sessions',
                    style: TextStyle(
                      color: darkTextColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    '${sessions.length} completed',
                    style: const TextStyle(
                      color: secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Sessions List
              Expanded(
                child: sessions.isEmpty
                    ? Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: lightPurple,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 42,
                        color: Color(0xFFA78BFA),
                      ),

                      SizedBox(height: 12),

                      Text(
                        'No study sessions yet',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      SizedBox(height: 5),

                      Text(
                        'Your completed sessions will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.separated(
                  itemCount: sessions.length,

                  separatorBuilder: (context, index) =>
                  const SizedBox(height: 10),

                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.all(15),

                      decoration: BoxDecoration(
                        color: lightPurple,
                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFEDE5FF),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              sessions[index],
                              style: const TextStyle(
                                color: darkTextColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          const Icon(
                            Icons.check_circle_rounded,
                            color: primaryColor,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              // Back Button
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(
                    Icons.arrow_back_rounded,
                  ),

                  label: const Text(
                    'Back to Focus Coach',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,

                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Statistics Card
  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color backgroundColor,
    required Color primaryColor,
    required Color darkTextColor,
    required Color secondaryTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(
            icon,
            color: primaryColor,
            size: 27,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              color: darkTextColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}