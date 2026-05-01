// lib/widgets/audio_narration_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AudioNarrationWidget extends StatefulWidget {
  final String text;
  final String title;

  const AudioNarrationWidget({
    super.key,
    required this.text,
    required this.title,
  });

  @override
  State<AudioNarrationWidget> createState() => _AudioNarrationWidgetState();
}

class _AudioNarrationWidgetState extends State<AudioNarrationWidget> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;
  double _speechRate = 0.4;
  double _speechPitch = 1.0;
  String? _selectedVoice;
  List<VoiceInfo> _availableVoices = [];

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('ru_RU');
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setPitch(_speechPitch);
    await _flutterTts.setVolume(1.0);

    try {
      final voices = await _flutterTts.getVoices;
      if (voices != null && voices.isNotEmpty) {
        setState(() {
          _availableVoices = voices.map<VoiceInfo>((voice) {
            final name = voice['name']?.toString() ?? '';
            return VoiceInfo(
              code: name,
              displayName: _getReadableVoiceName(name),
            );
          }).toList();

          // Выбираем первый русский голос или любой доступный
          final ruVoice = _availableVoices.firstWhere(
                (v) => v.code.contains('ru') || v.code.contains('RU'),
            orElse: () => _availableVoices.first,
          );
          _selectedVoice = ruVoice.code;
          _flutterTts.setVoice({'name': _selectedVoice!});
        });
      }
    } catch (e) {
      print('Ошибка получения голосов: $e');
    }

    _flutterTts.setCompletionHandler(() {
      setState(() => _isPlaying = false);
    });

    _flutterTts.setErrorHandler((msg) {
      setState(() => _isPlaying = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка озвучки: $msg')),
        );
      }
    });
  }

  // ✅ Преобразуем технические коды в красивые названия
  String _getReadableVoiceName(String code) {
    // Пример: "ru-RU-x-rud-local" -> "Русский (стандартный)"
    // Пример: "en-US-x-tbf-local" -> "English (US)"

    final parts = code.split('-');
    if (parts.isEmpty) return code;

    final language = parts[0].toLowerCase();
    final region = parts.length > 1 ? parts[1].toUpperCase() : '';

    // Словарь языков
    final languageNames = {
      'ru': 'Русский',
      'en': 'English',
      'zh': '中文',
      'de': 'Deutsch',
      'fr': 'Français',
      'es': 'Español',
      'it': 'Italiano',
      'ja': '日本語',
      'ko': '한국어',
      'pt': 'Português',
    };

    final languageName = languageNames[language] ?? language.toUpperCase();

    // Определяем тип голоса по суффиксу
    String voiceType = '';
    if (code.contains('rud')) {
      voiceType = '(стандартный)';
    } else if (code.contains('tbf')) {
      voiceType = '(улучшенный)';
    } else if (code.contains('network')) {
      voiceType = '(онлайн)';
    } else if (code.contains('local')) {
      voiceType = '(офлайн)';
    }

    if (region.isNotEmpty && region != 'X') {
      return '$languageName $region $voiceType'.trim();
    }
    return '$languageName $voiceType'.trim();
  }

  Future<void> _speak() async {
    await _flutterTts.stop();
    await _flutterTts.speak(widget.text);
    setState(() => _isPlaying = true);
  }

  Future<void> _stop() async {
    await _flutterTts.stop();
    setState(() => _isPlaying = false);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.volume_up, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Аудио-история',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton.extended(
                  onPressed: _isPlaying ? _stop : _speak,
                  icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                  label: Text(_isPlaying ? 'Стоп' : 'Слушать'),
                  backgroundColor: _isPlaying ? Colors.orange : Colors.teal,
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const Icon(Icons.speed, size: 20),
                const SizedBox(width: 8),
                Text('Скорость:', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Slider(
                    value: _speechRate,
                    min: 0.2,
                    max: 0.8,
                    divisions: 6,
                    label: _speechRate.toStringAsFixed(1),
                    onChanged: (value) async {
                      setState(() => _speechRate = value);
                      await _flutterTts.setSpeechRate(value);
                    },
                  ),
                ),
                Text(_speechRate.toStringAsFixed(1)),
              ],
            ),

            Row(
              children: [
                const Icon(Icons.music_note, size: 20),
                const SizedBox(width: 8),
                Text('Тон:', style: TextStyle(fontSize: 14)),
                Expanded(
                  child: Slider(
                    value: _speechPitch,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    label: _speechPitch.toStringAsFixed(1),
                    onChanged: (value) async {
                      setState(() => _speechPitch = value);
                      await _flutterTts.setPitch(value);
                    },
                  ),
                ),
                Text(_speechPitch.toStringAsFixed(1)),
              ],
            ),

            // ✅ Красивый выпадающий список
            if (_availableVoices.isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedVoice,
                decoration: const InputDecoration(
                  labelText: 'Голос',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _availableVoices
                    .map((voice) => DropdownMenuItem<String>(
                  value: voice.code,
                  child: Text(
                    voice.displayName,
                    style: const TextStyle(fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ))
                    .toList(),
                onChanged: (value) async {
                  if (value != null) {
                    setState(() => _selectedVoice = value);
                    await _flutterTts.setVoice({'name': value});
                  }
                },
                isExpanded: true,
              ),
            ],

            const SizedBox(height: 8),
            Text(
              '💡 Для эпичного звучания: скорость 0.3-0.4',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Класс для хранения информации о голосе
class VoiceInfo {
  final String code;
  final String displayName;

  VoiceInfo({
    required this.code,
    required this.displayName,
  });
}