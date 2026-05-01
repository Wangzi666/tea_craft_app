import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/tea_model.dart';
import '../services/history_service.dart';
import '../data/tea_database.dart'; // Для поиска чая по ID
import 'tea_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final rawHistory = await HistoryService.getHistory();

      // Обогащаем историю данными о чае (название, фото и т.д.)
      final enrichedHistory = rawHistory.map((entry) {
        final tea = teaCatalog.firstWhere(
              (t) => t.id == entry['teaId'],
          orElse: () => TeaModel(
            id: 'unknown',
            name: 'Удаленный чай',
            nameOriginal: 'Unknown',
            category: TeaCategory.green,
            description: 'Этот чай больше не доступен в базе',
            region: '-',
            recommendedTemp: 80,
            recommendedTime: 30,
            strength: TeaStrength.medium,
            energy: TeaEnergy.moderate,
            color: TeaColor.yellowGreen,
            taste: TeaTaste.fresh,
            aroma: TeaAroma.fresh,
          ),
        );
        return {
          'tea': tea,
          'date': entry['date'],
          'rating': entry['rating'] ?? 0,
          'id': entry['teaId'],
        };
      }).toList();

      setState(() {
        _history = enrichedHistory;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteHistory(String teaId) async {
    await HistoryService.removeHistory(teaId);
    await _loadHistory();
  }

  Future<void> _updateRating(String teaId, int rating) async {
    await HistoryService.updateRating(teaId, rating);
    await _loadHistory();
  }

  Future<void> _clearAll() async {
    await HistoryService.clearHistory();
    await _loadHistory();
  }

  // Цвет фона в зависимости от категории чая (как обложки альбомов)
  Color _getCategoryColor(TeaCategory category) {
    switch (category) {
      case TeaCategory.white: return Colors.blueGrey;
      case TeaCategory.green: return Colors.green[700]!;
      case TeaCategory.yellow: return Colors.amber[700]!;
      case TeaCategory.oolong: return Colors.teal[700]!;
      case TeaCategory.red: return Colors.red[700]!;
      case TeaCategory.puErh: return Colors.brown[700]!;
      case TeaCategory.dark: return Colors.grey[800]!;
      case TeaCategory.flower: return Colors.pink[700]!;
      case TeaCategory.blended: return Colors.deepPurple[700]!;
      case TeaCategory.herb: return Colors.lime[700]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Spotify Dark Background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'История',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: Colors.grey[850],
                    title: const Text('Очистить историю?', style: TextStyle(color: Colors.white)),
                    content: const Text('Это действие нельзя отменить.', style: TextStyle(color: Colors.grey)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Очистить', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true) _clearAll();
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _history.isEmpty
          ? _buildEmptyState()
          : _buildList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 80, color: Colors.grey[700]),
          const SizedBox(height: 16),
          Text(
            'Вы еще не заваривали чай',
            style: TextStyle(fontSize: 18, color: Colors.grey[400]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Перейти в каталог', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final item = _history[index];
        final TeaModel tea = item['tea'];
        final int rating = item['rating'];
        final DateTime date = item['date'];

        return Slidable(
          key: ValueKey(tea.id),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => _deleteHistory(tea.id),
                backgroundColor: Colors.red[800]!,
                foregroundColor: Colors.white,
                icon: Icons.delete,
                label: 'Удалить',
              ),
            ],
          ),
          child: Card(
            color: Colors.transparent,
            elevation: 0,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeaDetailScreen(tea: tea),
                  ),
                ).then((_) => _loadHistory()); // Обновить при возврате
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[800]!),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Cover Art (Gradient Box)
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getCategoryColor(tea.category),
                            Colors.black,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(
                          _getCategoryIcon(tea.category),
                          color: Colors.white.withOpacity(0.8),
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tea.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            tea.nameOriginal,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(
                                _formatDate(date),
                                style: TextStyle(color: Colors.grey[600], fontSize: 11),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Rating
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () => _updateRating(tea.id, index + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Icon(
                              index < rating ? Icons.star : Icons.star_border,
                              color: index < rating ? Colors.amber : Colors.grey[700],
                              size: 18,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'Сегодня';
    if (difference == 1) return 'Вчера';
    if (difference < 7) return '$difference дн. назад';
    return '${date.day}.${date.month}.${date.year}';
  }

  IconData _getCategoryIcon(TeaCategory category) {
    switch (category) {
      case TeaCategory.green: return Icons.eco;
      case TeaCategory.white: return Icons.snowing; // Custom or use Icons.ac_unit
      case TeaCategory.yellow: return Icons.wb_sunny;
      case TeaCategory.oolong: return Icons.opacity;
      case TeaCategory.red: return Icons.local_fire_department;
      case TeaCategory.puErh: return Icons.auto_stories;
      case TeaCategory.dark: return Icons.nights_stay;
      case TeaCategory.flower: return Icons.local_florist;
      case TeaCategory.blended: return Icons.shuffle;
      case TeaCategory.herb: return Icons.grass;
    }
  }
}