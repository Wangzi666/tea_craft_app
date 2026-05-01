// lib/screens/tea_detail_screen.dart
import 'package:flutter/material.dart';
import '../models/tea_model.dart';
import '../services/history_service.dart';
import '../widgets/audio_narration_widget.dart'; // Ваш аудио-виджет

class TeaDetailScreen extends StatefulWidget {
  final TeaModel tea;

  const TeaDetailScreen({Key? key, required this.tea}) : super(key: key);

  @override
  State<TeaDetailScreen> createState() => _TeaDetailScreenState();
}

class _TeaDetailScreenState extends State<TeaDetailScreen> {
  bool _isInHistory = false;

  @override
  void initState() {
    super.initState();
    _addToHistory();
    _checkHistory();
  }

  Future<void> _addToHistory() async {
    await HistoryService.addToHistory(widget.tea.id);
  }

  Future<void> _checkHistory() async {
    final history = await HistoryService.getRawHistory();
    final exists = history.any((entry) => entry['teaId'] == widget.tea.id);
    if (mounted) setState(() => _isInHistory = exists);
  }

  // Цвет градиента на основе категории
  Color _getThemeColor() {
    switch (widget.tea.category) {
      case TeaCategory.white: return Colors.blueGrey.shade700;
      case TeaCategory.green: return Colors.green.shade800;
      case TeaCategory.yellow: return Colors.amber.shade700;
      case TeaCategory.oolong: return Colors.teal.shade700;
      case TeaCategory.red: return Colors.red.shade900;
      case TeaCategory.puErh: return Colors.brown.shade800;
      case TeaCategory.dark: return Colors.grey.shade800;
      case TeaCategory.flower: return Colors.pink.shade700;
      case TeaCategory.blended: return Colors.deepPurple.shade700;
      case TeaCategory.herb: return Colors.lightGreen.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _getThemeColor();

    return Scaffold(
      backgroundColor: const Color(0xFF121212), // Dark background
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HERO HEADER (Визуальная часть)
            Stack(
              children: [
                Container(
                  height: 320,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [themeColor, const Color(0xFF121212)],
                    ),
                  ),
                ),
                // Content inside Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.tea.category.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tea Name (Hero Animation Target)
                      Hero(
                        tag: widget.tea.id, // Важно: должен совпадать с tea_list_screen
                        child: Text(
                          widget.tea.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                        ),
                      ),

                      // Original Name
                      if (widget.tea.nameOriginal.isNotEmpty)
                        Text(
                          widget.tea.nameOriginal,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 18,
                            fontFamily: 'serif', // Если есть китайский шрифт
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            // 2. BREWING INFO CARDS (Карточки заваривания)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                margin: const EdgeInsets.only(top: -40),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildBrewingStat(Icons.thermostat, '${widget.tea.recommendedTemp}°C', 'Температура'),
                      _buildBrewingStat(Icons.timer_outlined, '${widget.tea.recommendedTime} сек', 'Время'),
                      _buildBrewingStat(Icons.water_drop, _getStrengthText(), 'Крепость'),
                    ],
                  ),
                ),
              ),
            ),

            // 3. ACTION BUTTONS (Действия)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Логика таймера
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('🍵 Таймер запущен!')),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Заварить'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: _isInHistory ? Colors.green : Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      icon: Icon(_isInHistory ? Icons.check : Icons.bookmark_border, color: Colors.white),
                      onPressed: _addToHistory,
                    ),
                  ),
                ],
              ),
            ),

            // 4. DESCRIPTION & LEGEND (Описание и Легенда)
            if (widget.tea.description.isNotEmpty)
              _buildSection('Описание', widget.tea.description),

            if (widget.tea.history != null && widget.tea.history!.isNotEmpty)
              _buildSection('История и Легенда', widget.tea.history!),

            // 5. AUDIO NARRATION (Аудио-плеер)
            if (widget.tea.history != null && widget.tea.history!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: AudioNarrationWidget(
                  title: 'История: ${widget.tea.name}',
                  text: widget.tea.history!,
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Helper: Карточка заваривания
  Widget _buildBrewingStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Helper: Секция с текстом
  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  String _getStrengthText() {
    switch (widget.tea.strength) {
      case TeaStrength.light: return 'Лёгкий';
      case TeaStrength.medium: return 'Средний';
      case TeaStrength.strong: return 'Крепкий';
    }
  }
}