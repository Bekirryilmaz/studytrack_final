import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/app_user.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _authService = AuthService();
  final _databaseService = DatabaseService();

  bool _isLoading = true;
  bool _isSaving = false;

  final _dailyGoalController = TextEditingController();
  final _weeklyGoalController = TextEditingController();
  
  // Ders bazlı hedefler
  List<Map<String, dynamic>> _subjectGoals = [];
  final _newSubjectController = TextEditingController();
  final _newSubjectGoalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _dailyGoalController.dispose();
    _weeklyGoalController.dispose();
    _newSubjectController.dispose();
    _newSubjectGoalController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      String? userId = _authService.currentUser?.uid;
      if (userId != null) {
        AppUser? user = await _databaseService.getUser(userId);

        if (mounted && user != null) {
          setState(() {
            _dailyGoalController.text = user.dailyGoalMin.toString();
            _weeklyGoalController.text = user.weeklyGoalMin.toString();
            
            // Ders bazlı hedefleri yükle
            if (user.subjectGoals != null) {
              _subjectGoals = user.subjectGoals!.entries
                  .map((e) => {'subject': e.key, 'goal': e.value})
                  .toList();
            }
            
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

  Future<void> _saveGoals() async {
    int? dailyGoal = int.tryParse(_dailyGoalController.text);
    int? weeklyGoal = int.tryParse(_weeklyGoalController.text);

    if (dailyGoal == null || dailyGoal < 1 || dailyGoal > 720) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Günlük hedef 1-720 dakika arasında olmalı'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (weeklyGoal == null || weeklyGoal < 1 || weeklyGoal > 5040) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Haftalık hedef 1-5040 dakika arasında olmalı'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      String? userId = _authService.currentUser?.uid;
      if (userId != null) {
        // Ders bazlı hedefleri Map'e çevir
        Map<String, int> subjectGoalsMap = {};
        for (var item in _subjectGoals) {
          subjectGoalsMap[item['subject']] = item['goal'];
        }

        String? error = await _databaseService.updateUser(userId, {
          'dailyGoalMin': dailyGoal,
          'weeklyGoalMin': weeklyGoal,
          'subjectGoals': subjectGoalsMap,
        });

        if (mounted) {
          if (error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error), backgroundColor: Colors.red),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Hedefler kaydedildi!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }

    setState(() => _isSaving = false);
  }

  void _addSubjectGoal() {
    String subject = _newSubjectController.text.trim();
    int? goal = int.tryParse(_newSubjectGoalController.text);

    if (subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ders adı boş olamaz'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (goal == null || goal < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geçerli bir hedef süresi girin'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Aynı ders var mı kontrol et
    bool exists = _subjectGoals.any(
      (item) => item['subject'].toLowerCase() == subject.toLowerCase(),
    );

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu ders zaten eklenmiş'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _subjectGoals.add({'subject': subject, 'goal': goal});
      _newSubjectController.clear();
      _newSubjectGoalController.clear();
    });
  }

  void _removeSubjectGoal(int index) {
    setState(() {
      _subjectGoals.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedeflerim'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Genel Hedefler Kartı
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.flag_rounded,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Genel Hedefler',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _dailyGoalController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Günlük Hedef (dakika)',
                              prefixIcon: const Icon(Icons.today_outlined),
                              border: const OutlineInputBorder(),
                              helperText: 'Örnek: 120 dk = 2 saat',
                              suffixText: 'dk',
                            ),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: _weeklyGoalController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Haftalık Hedef (dakika)',
                              prefixIcon: const Icon(Icons.date_range_outlined),
                              border: const OutlineInputBorder(),
                              helperText: 'Örnek: 600 dk = 10 saat',
                              suffixText: 'dk',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Ders Bazlı Hedefler
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.book_rounded,
                                color: Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Ders Bazlı Hedefler (Haftalık)',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Her ders için haftalık çalışma hedefi belirleyin',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Yeni ders ekleme
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: _newSubjectController,
                                  decoration: const InputDecoration(
                                    labelText: 'Ders Adı',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _newSubjectGoalController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'dk',
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _addSubjectGoal,
                                icon: const Icon(Icons.add_circle),
                                color: Colors.green,
                                iconSize: 36,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Eklenen dersler listesi
                          if (_subjectGoals.isEmpty)
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'Henüz ders hedefi eklenmedi',
                                  style: TextStyle(color: Colors.grey[500]),
                                ),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _subjectGoals.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final item = _subjectGoals[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.orange.withOpacity(0.1),
                                    child: Text(
                                      item['subject'][0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(item['subject']),
                                  subtitle: Text(
                                    '${item['goal']} dk / hafta',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    color: Colors.red,
                                    onPressed: () => _removeSubjectGoal(index),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kaydet butonu
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveGoals,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Hedefleri Kaydet',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
