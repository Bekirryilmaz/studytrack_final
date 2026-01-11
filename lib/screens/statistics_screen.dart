import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/study_session.dart';
import '../models/app_user.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();

  bool _isLoading = true;
  Map<String, int> _dailyTotals = {};
  List<StudySession> _recentSessions = [];
  AppUser? _user;
  int _todayMinutes = 0;
  Map<String, int> _subjectTotals = {};

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);

    try {
      String? userId = _authService.currentUser?.uid;
      if (userId != null) {
        // Kullanıcı bilgilerini al
        AppUser? user = await _databaseService.getUser(userId);
        
        // Bugünün çalışma süresini al
        int todayMin = await _databaseService.getTodayStudyMinutes(userId);

        // Son 7 günün toplamlarını al
        Map<String, int> totals =
            await _databaseService.getLast7DaysTotal(userId);

        // Son oturumları al
        List<StudySession> sessions =
            await _databaseService.getLast7DaysSessions(userId);

        // Ders bazlı toplamları hesapla
        Map<String, int> subjectTotals = {};
        for (var session in sessions) {
          subjectTotals[session.lessonName] = 
              (subjectTotals[session.lessonName] ?? 0) + session.durationMin;
        }

        if (mounted) {
          setState(() {
            _user = user;
            _todayMinutes = todayMin;
            _dailyTotals = totals;
            _recentSessions = sessions;
            _subjectTotals = subjectTotals;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veri yüklenemedi: $e')),
        );
      }
    }
  }

  int _getTotalMinutes() {
    return _dailyTotals.values.fold(0, (sum, min) => sum + min);
  }

  double _getDailyGoalPercentage() {
    if (_user == null || _user!.dailyGoalMin == 0) return 0;
    double percentage = (_todayMinutes / _user!.dailyGoalMin) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  double _getWeeklyGoalPercentage() {
    if (_user == null || _user!.weeklyGoalMin == 0) return 0;
    int weeklyTotal = _getTotalMinutes();
    double percentage = (weeklyTotal / _user!.weeklyGoalMin) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  String _formatDuration(int minutes) {
    if (minutes >= 60) {
      int hours = minutes ~/ 60;
      int mins = minutes % 60;
      return '$hours sa $mins dk';
    }
    return '$minutes dk';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatistics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGoalProgressCard(),
                    const SizedBox(height: 16),
                    
                    _buildSummaryCard(),
                    const SizedBox(height: 24),

                    _buildSubjectSummary(),
                    const SizedBox(height: 24),

                    const Text(
                      'Son 7 Gün',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildChart(),
                    const SizedBox(height: 24),

                    const Text(
                      'Son Çalışmalar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSessionsList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGoalProgressCard() {
    double dailyProgress = _getDailyGoalPercentage();
    double weeklyProgress = _getWeeklyGoalPercentage();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_rounded, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Hedef Tamamlama',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Günlük Hedef
            Row(
              children: [
                const Icon(Icons.today, size: 20, color: Colors.blue),
                const SizedBox(width: 8),
                const Text('Günlük Hedef'),
                const Spacer(),
                Text(
                  '%${dailyProgress.toInt()}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: dailyProgress >= 100 ? Colors.green : Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: dailyProgress / 100,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  dailyProgress >= 100 ? Colors.green : Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$_todayMinutes dk / ${_user?.dailyGoalMin ?? 120} dk',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            
            // Haftalık Hedef
            Row(
              children: [
                const Icon(Icons.date_range, size: 20, color: Colors.orange),
                const SizedBox(width: 8),
                const Text('Haftalık Hedef'),
                const Spacer(),
                Text(
                  '%${weeklyProgress.toInt()}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: weeklyProgress >= 100 ? Colors.green : Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: weeklyProgress / 100,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  weeklyProgress >= 100 ? Colors.green : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_getTotalMinutes()} dk / ${_user?.weeklyGoalMin ?? 600} dk',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectSummary() {
    if (_subjectTotals.isEmpty) {
      return const SizedBox.shrink();
    }

    // En çok çalışılan dersleri sırala
    var sortedSubjects = _subjectTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    List<Color> colors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFF9800),
      const Color(0xFF9C27B0),
      const Color(0xFFE91E63),
      const Color(0xFF00BCD4),
      const Color(0xFF795548),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ders Bazlı Çalışma Süreleri',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: sortedSubjects.asMap().entries.map((entry) {
                int index = entry.key;
                var subject = entry.value;
                Color color = colors[index % colors.length];
                int totalMin = _getTotalMinutes();
                double percentage = totalMin > 0 ? (subject.value / totalMin) * 100 : 0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: Text(
                          subject.key,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percentage / 100,
                            minHeight: 8,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 70,
                        child: Text(
                          _formatDuration(subject.value),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    int totalMin = _getTotalMinutes();
    int avgMin = _dailyTotals.isNotEmpty ? totalMin ~/ 7 : 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Icon(Icons.timer,
                    color: Theme.of(context).primaryColor, size: 32),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(totalMin),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Toplam',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            // Dikey çizgi
            Container(
              height: 60,
              width: 1,
              color: Colors.grey[300],
            ),
            Column(
              children: [
                Icon(Icons.analytics, color: Colors.orange, size: 32),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(avgMin),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Günlük Ort.',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            Container(
              height: 60,
              width: 1,
              color: Colors.grey[300],
            ),
            Column(
              children: [
                Icon(Icons.book, color: Colors.green, size: 32),
                const SizedBox(height: 8),
                Text(
                  '${_recentSessions.length}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Oturum',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    if (_dailyTotals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(
            child: Text('Henüz veri yok'),
          ),
        ),
      );
    }

    List<String> days = _dailyTotals.keys.toList();
    List<int> values = _dailyTotals.values.toList();
    double maxY = (values.reduce((a, b) => a > b ? a : b)).toDouble();
    if (maxY < 60) maxY = 60; // Minimum 1 saat göster

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${values[groupIndex]} dk',
                      const TextStyle(color: Colors.white),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      int index = value.toInt();
                      if (index >= 0 && index < days.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            days[index],
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      return const Text('');
                    },
                    reservedSize: 40,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toInt()} dk',
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                    reservedSize: 45,
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(
                days.length,
                (index) => BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: values[index].toDouble(),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF7CB9E8),
                          Color(0xFF4A90D9),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                      width: 24,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxY,
                        color: Colors.grey.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSessionsList() {
    if (_recentSessions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.history, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 8),
                Text(
                  'Henüz çalışma kaydı yok',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _recentSessions.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          StudySession session = _recentSessions[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Icon(
                Icons.book,
                color: Theme.of(context).primaryColor,
              ),
            ),
            title: Text(
              session.lessonName,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              DateFormat('dd MMM yyyy, HH:mm', 'tr_TR').format(session.date),
            ),
            trailing: Text(
              _formatDuration(session.durationMin),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
