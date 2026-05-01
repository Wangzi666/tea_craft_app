// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/tea_model.dart';
import 'tea_list_screen.dart';
import 'favorites_screen.dart';
import 'history_screen.dart'; // Импорт для истории

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Не удалось открыть $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mehiteado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? Colors.grey[850] : Colors.teal[600],
        foregroundColor: Colors.white,
      ),
      drawer: _buildDrawer(context), // <-- Боковое меню
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Приветствие
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark ? [Colors.teal[800]!, Colors.teal[600]!] : [Colors.teal[600]!, Colors.teal[400]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Добро пожаловать!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Исследуйте мир китайского чая', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Разделы
            const Text('Разделы', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildQuickActionCard(context, 'Каталог', Icons.restaurant_menu, Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: null))))),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickActionCard(context, 'Избранное', Icons.favorite, Colors.red, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen())))),
              ],
            ),
            const SizedBox(height: 24),

            // Категории чая
            const Text('Категории чая', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildCategoryCard('Белый', TeaCategory.white, Icons.ac_unit, Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.white)))),
                _buildCategoryCard('Зелёный', TeaCategory.green, Icons.spa, Colors.green, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.green)))),
                _buildCategoryCard('Жёлтый', TeaCategory.yellow, Icons.light_mode, Colors.amber, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.yellow)))),
                _buildCategoryCard('Светлые улуны', null, Icons.spa, Colors.teal.shade200, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.oolong, style: 'light')))),
                _buildCategoryCard('Тёмные улуны', null, Icons.local_fire_department, Colors.teal.shade800, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.oolong, style: 'dark')))),
                _buildCategoryCard('Красный', TeaCategory.red, Icons.local_fire_department, Colors.red, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.red)))),
                _buildCategoryCard('Тёмный', TeaCategory.dark, Icons.grass, Colors.brown, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.dark)))),
                _buildCategoryCard('Пуэр', TeaCategory.puErh, Icons.auto_stories, Colors.orange[800]!, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.puErh)))),
                _buildCategoryCard('Цветочный', TeaCategory.flower, Icons.local_florist, Colors.pink, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.flower)))),
                _buildCategoryCard('Травяные', TeaCategory.herb, Icons.park, Colors.green[700]!, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.herb)))),
                _buildCategoryCard('Купаж', TeaCategory.blended, Icons.auto_awesome, Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: TeaCategory.blended)))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // === БОКОВОЕ МЕНЮ ===
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(padding: EdgeInsets.zero, children: [
        DrawerHeader(
          decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.teal[600]!, Colors.teal[400]!])),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
            const Text('Mehiteado', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Чайный клуб', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
          ]),
        ),

        // Пункты меню
        ListTile(leading: const Icon(Icons.restaurant_menu), title: const Text('Каталог чаёв'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => TeaListScreen(category: null))); }),
        ListTile(leading: const Icon(Icons.favorite), title: const Text('Избранное'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen())); }),

        // === НОВЫЙ ПУНКТ: ИСТОРИЯ ===
        ListTile(leading: const Icon(Icons.history), title: const Text('История чаепитий'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())); }),

        const Divider(),
        const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 12), child: Text('Мы в соцсетях', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey))),
        ListTile(leading: const Icon(Icons.camera_alt, color: Colors.pink), title: const Text('Instagram'), trailing: const Icon(Icons.open_in_new, size: 16), onTap: () { Navigator.pop(context); _launchURL('https://instagram.com/ВАШ_НИК'); }),
        ListTile(leading: const Icon(Icons.music_note, color: Colors.black), title: const Text('TikTok'), trailing: const Icon(Icons.open_in_new, size: 16), onTap: () { Navigator.pop(context); _launchURL('https://tiktok.com/@ВАШ_НИК'); }),
        ListTile(leading: const Icon(Icons.play_circle, color: Colors.red), title: const Text('YouTube'), trailing: const Icon(Icons.open_in_new, size: 16), onTap: () { Navigator.pop(context); _launchURL('https://youtube.com/@ВАШ_КАНАЛ'); }),
        const Divider(),
        ListTile(leading: const Icon(Icons.info), title: const Text('О приложении'), onTap: () { Navigator.pop(context); showDialog(context: context, builder: (_) => AlertDialog(title: const Text('Mehiteado'), content: const Text('Приложение для ценителей китайского чая.\nВерсия 1.0.0'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))])); }),
      ]),
    );
  }

  // === ВСПОМОГАТЕЛЬНЫЕ ВИДЖЕТЫ ===
  Widget _buildQuickActionCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.3))), child: Column(children: [Icon(icon, size: 40, color: color), const SizedBox(height: 12), Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color))])));
  }

  Widget _buildCategoryCard(String title, TeaCategory? category, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(onTap: onTap, child: Container(decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.2))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, size: 36, color: color), const SizedBox(height: 8), Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color), textAlign: TextAlign.center)])));
  }
}