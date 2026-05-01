import 'package:flutter/material.dart';
import '../models/tea_model.dart';
import '../data/tea_database.dart';
import 'tea_detail_screen.dart';

class TeaListScreen extends StatefulWidget {
  final TeaCategory? category;
  final String? style; // Для улунов: 'light' или 'dark'

  const TeaListScreen({Key? key, this.category, this.style}) : super(key: key);

  @override
  State<TeaListScreen> createState() => _TeaListScreenState();
}

class _TeaListScreenState extends State<TeaListScreen> {
  List<TeaModel> _filteredTeas = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _filterTeas();
  }

  void _filterTeas() {
    List<TeaModel> teas = teaCatalog;

    // Фильтр по категории
    if (widget.category != null) {
      teas = teas.where((tea) => tea.category == widget.category).toList();

      // Дополнительный фильтр по стилю для улунов
      if (widget.category == TeaCategory.oolong && widget.style != null) {
        teas = teas.where((tea) => tea.style == widget.style).toList();
      }
    }

    // Фильтр по поиску
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      teas = teas.where((tea) {
        return tea.name.toLowerCase().contains(query) ||
            tea.region.toLowerCase().contains(query) ||
            tea.nameOriginal.toLowerCase().contains(query) ||
            tea.description.toLowerCase().contains(query);
      }).toList();
    }

    setState(() {
      _filteredTeas = teas;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _getAppBarTitle(),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Поиск
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                onChanged: (value) {
                  _searchQuery = value;
                  _filterTeas();
                },
                decoration: InputDecoration(
                  hintText: 'Найти чай, регион...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      _searchQuery = '';
                      _filterTeas();
                    },
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
              ),
            ),
          ),

          // Счётчик результатов
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_filteredTeas.length} сортов',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Список чаёв
          Expanded(
            child: _filteredTeas.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[700]),
                  const SizedBox(height: 16),
                  Text(
                    'Ничего не найдено',
                    style: TextStyle(color: Colors.grey[400], fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _searchQuery = '';
                      _filterTeas();
                    },
                    child: const Text('Сбросить поиск'),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              itemCount: _filteredTeas.length,
              itemBuilder: (context, index) {
                final tea = _filteredTeas[index];
                return _buildTeaCard(tea, context, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- Виджет карточки чая ---
  Widget _buildTeaCard(TeaModel tea, BuildContext context, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TeaDetailScreen(tea: tea),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Иконка категории с цветом
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getCategoryColor(tea.category),
                        _getCategoryColor(tea.category).withOpacity(0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getCategoryIcon(tea.category),
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // Информация о чае
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tea.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              tea.region,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Теги (Температура и Время)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _buildTag(Icons.thermostat, '${tea.recommendedTemp}°C'),
                          _buildTag(Icons.timer_outlined, '${tea.recommendedTime} сек'),
                        ],
                      ),
                    ],
                  ),
                ),

                // Стрелка
                const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Вспомогательный виджет тега ---
  Widget _buildTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  // --- Логика UI: заголовок ---
  String _getAppBarTitle() {
    if (widget.category == null) return 'Все чаи';
    if (widget.category == TeaCategory.oolong && widget.style != null) {
      return widget.style == 'light' ? 'Светлые улуны' : 'Тёмные улуны';
    }
    switch (widget.category) {
      case TeaCategory.white:
        return 'Белые чаи';
      case TeaCategory.green:
        return 'Зелёные чаи';
      case TeaCategory.yellow:
        return 'Жёлтые чаи';
      case TeaCategory.oolong:
        return 'Улуны';
      case TeaCategory.red:
        return 'Красные чаи';
      case TeaCategory.puErh:
        return 'Пуэры';
      case TeaCategory.dark:
        return 'Тёмные чаи';
      case TeaCategory.flower:
        return 'Цветочные';
      case TeaCategory.blended:
        return 'Купажи';
      case TeaCategory.herb:
        return '🌿 Травяные';
      default:
        return 'Чай';
    }
  }

  // --- Логика UI: цвет категории ---
  Color _getCategoryColor(TeaCategory category) {
    switch (category) {
      case TeaCategory.white:
        return Colors.grey.shade400;
      case TeaCategory.green:
        return Colors.green.shade600;
      case TeaCategory.yellow:
        return Colors.amber.shade600;
      case TeaCategory.oolong:
        return Colors.teal.shade600;
      case TeaCategory.red:
        return Colors.red.shade600;
      case TeaCategory.puErh:
        return Colors.brown.shade600;
      case TeaCategory.dark:
        return Colors.grey.shade800;
      case TeaCategory.flower:
        return Colors.pink.shade500;
      case TeaCategory.blended:
        return Colors.deepPurple.shade500;  // ✅ ИСПРАВЛЕНО: был Icons.shuffle
      case TeaCategory.herb:
        return Colors.lime.shade600;
      default:
        return Colors.blue;
    }
  }

  // --- Логика UI: иконка категории ---
  IconData _getCategoryIcon(TeaCategory category) {
    switch (category) {
      case TeaCategory.white:
        return Icons.ac_unit;
      case TeaCategory.green:
        return Icons.eco;
      case TeaCategory.yellow:
        return Icons.wb_sunny;
      case TeaCategory.oolong:
        return Icons.opacity;
      case TeaCategory.red:
        return Icons.local_fire_department;
      case TeaCategory.puErh:
        return Icons.auto_stories;
      case TeaCategory.dark:
        return Icons.nights_stay;
      case TeaCategory.flower:
        return Icons.local_florist;
      case TeaCategory.blended:
        return Icons.shuffle; // <-- Исправлено: Icons.blend не существует
      case TeaCategory.herb: // <-- Важно
        return Icons.grass;
      default:
        return Icons.coffee;
    }
  }
}