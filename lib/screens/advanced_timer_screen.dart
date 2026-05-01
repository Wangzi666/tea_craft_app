// lib/screens/advanced_timer_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/brewing_recipe.dart';
import '../models/tea_model.dart';
import 'package:share_plus/share_plus.dart';

class AdvancedTimerScreen extends StatefulWidget {
  final TeaModel tea;
  final BrewingRecipe? initialRecipe;

  const AdvancedTimerScreen({
    super.key,
    required this.tea,
    this.initialRecipe,
  });

  @override
  State<AdvancedTimerScreen> createState() => _AdvancedTimerScreenState();
}

class _AdvancedTimerScreenState extends State<AdvancedTimerScreen> {
  late BrewingRecipe _recipe;
  int _currentStep = 0;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  Timer? _timer;

  // Исправлено: корректная инициализация списка состояний шагов
  late List<bool> _completedSteps;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe ?? BrewingRecipe.gongfuClassic(
      widget.tea.id,
      widget.tea.recommendedTemp,
    );
    _remainingSeconds = _recipe.steps.first.durationSeconds;
    // Исправлено: создание списка false на каждый шаг
    _completedSteps = List.generate(_recipe.steps.length, (_) => false);
  }

  void _startTimer() {
    if (_currentStep >= _recipe.steps.length) return;

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _completeStep();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _currentStep = 0;
      _remainingSeconds = _recipe.steps.first.durationSeconds;
      _completedSteps = List.generate(_recipe.steps.length, (_) => false);
    });
  }

  void _completeStep() {
    _timer?.cancel();
    setState(() {
      _completedSteps[_currentStep] = true;
      _isRunning = false;
    });

    _showStepCompleteDialog();
  }

  void _nextStep() {
    if (_currentStep < _recipe.steps.length - 1) {
      setState(() {
        _currentStep++;
        _remainingSeconds = _recipe.steps[_currentStep].durationSeconds;
      });
      _startTimer();
    } else {
      _showBrewingCompleteDialog();
    }
  }

  void _showStepCompleteDialog() {
    // Вибрация (если поддерживается)
    // HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Пролив ${_currentStep + 1} готов! 🍵'),
        content: Text(
          _currentStep < _recipe.steps.length - 1
              ? 'Готовы к следующему проливу?'
              : 'Все проливы завершены!',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pauseTimer(); // Просто пауза
            },
            child: const Text('Пауза'),
          ),
          if (_currentStep < _recipe.steps.length - 1)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _nextStep();
              },
              child: const Text('Следующий'),
              style: TextButton.styleFrom(foregroundColor: Colors.teal),
            ),
        ],
      ),
    );
  }

  void _showBrewingCompleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Чаепитие завершено! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Всего проливов: ${_recipe.totalInfusions}'),
            const SizedBox(height: 8),
            Text('Общее время: ${_formatDuration(_recipe.totalBrewingTime)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отлично'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _shareRecipe();
            },
            icon: const Icon(Icons.share),
            label: const Text('Поделиться'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareRecipe() async {
    final methodEmoji = BrewingRecipe.getMethodEmoji(_recipe.method);
    final methodLabel = _recipe.name;

    // Формируем текст для шаринга
    final stepsText = _recipe.steps.map((s) {
      return '${s.number}. ${s.durationText}${s.note?.isNotEmpty == true ? ' (${s.note})' : ''}';
    }).join('\n');

    final text = '''
$methodEmoji $methodLabel
🍵 ${widget.tea.name} (${widget.tea.nameOriginal})

📊 Параметры:
• Чай: ${_recipe.teaWeightGrams}г
• Вода: ${_recipe.waterVolumeMl}мл
• Температура: ${_recipe.temperature}°C
${_recipe.equipment != null ? '• Посуда: ${_recipe.equipment}\n' : ''}

⏱️ Проливы:
$stepsText

${_recipe.description ?? ''}

Создано в Mehiteado
''';

    await Share.share(text, subject: 'Рецепт: ${widget.tea.name}');
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '$hours ч ${minutes.toString().padLeft(2, '0')} мин';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentInfusion = _recipe.steps[_currentStep];
    final progress = (_currentStep + 1) / _recipe.steps.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tea.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareRecipe,
          ),
        ],
      ),
      body: Column(
        children: [
          // Прогресс-бар проливов
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
          ),
          const SizedBox(height: 24),

          // Номер текущего пролива
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Пролив ${_currentStep + 1} из ${_recipe.totalInfusions}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (currentInfusion.note?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '💡 ${currentInfusion.note}',
                style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic, fontSize: 14),
              ),
            ),
          const SizedBox(height: 32),

          // Таймер (Круг)
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isRunning
                  ? Colors.teal.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              border: Border.all(
                color: _isRunning ? Colors.teal : Colors.grey,
                width: 8,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatDuration(_remainingSeconds),
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: _isRunning ? Colors.teal : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isRunning ? 'Заваривается...' : 'Готов',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Кнопки управления
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                icon: const Icon(Icons.refresh),
                onPressed: _resetTimer,
                tooltip: 'Сброс',
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: _isRunning ? _pauseTimer : _startTimer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  backgroundColor: _isRunning ? Colors.orange : Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 28),
                label: Text(
                  _isRunning ? 'Пауза' : 'Старт',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Список всех проливов
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Все проливы',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _recipe.steps.length,
                      itemBuilder: (context, index) {
                        final step = _recipe.steps[index];
                        final isCurrent = index == _currentStep;
                        final isCompleted = _completedSteps[index];

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? Colors.teal.withOpacity(0.1)
                                : isCompleted
                                ? Colors.green.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCurrent
                                  ? Colors.teal
                                  : isCompleted
                                  ? Colors.green
                                  : Colors.grey[300]!,
                              width: isCurrent ? 2 : 1,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isCompleted
                                  ? Colors.green
                                  : isCurrent
                                  ? Colors.teal
                                  : Colors.grey,
                              // Исправлено: используем Текст вместо иконки number_sharp
                              child: Text(
                                isCompleted ? '✓' : '${step.number}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              'Пролив ${step.number}',
                              style: TextStyle(
                                decoration: isCompleted ? TextDecoration.lineThrough : null,
                                color: isCompleted ? Colors.grey[600] : Colors.black87,
                              ),
                            ),
                            subtitle: Text(
                              step.note?.isNotEmpty == true ? step.note! : 'Стандартный',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                            trailing: Text(
                              step.durationText,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isCurrent ? Colors.teal : Colors.grey[700],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}