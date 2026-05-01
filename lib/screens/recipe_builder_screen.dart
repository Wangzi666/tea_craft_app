// lib/screens/recipe_builder_screen.dart
import 'package:flutter/material.dart';
import '../models/tea_model.dart';
import '../models/brewing_recipe.dart';
import 'advanced_timer_screen.dart';

class RecipeBuilderScreen extends StatefulWidget {
  final TeaModel tea;
  const RecipeBuilderScreen({super.key, required this.tea});

  @override
  State<RecipeBuilderScreen> createState() => _RecipeBuilderScreenState();
}

class _RecipeBuilderScreenState extends State<RecipeBuilderScreen> {
  BrewingMethod _selectedMethod = BrewingMethod.gongfuClassic;
  int _teaWeight = 7;
  int _waterVolume = 100;
  int _temperature = 95;
  final List<InfusionStep> _customSteps = [];
  String? _selectedEquipment;

  // Определяем, деликатный ли чай (белый, зелёный, жёлтый)
  bool get _isDelicate =>
      widget.tea.category == TeaCategory.white ||
          widget.tea.category == TeaCategory.green ||
          widget.tea.category == TeaCategory.yellow;

  @override
  void initState() {
    super.initState();
    _temperature = widget.tea.recommendedTemp;
    _loadPreset(_selectedMethod);
  }

  void _loadPreset(BrewingMethod method) {
    BrewingRecipe preset;
    switch (method) {
      case BrewingMethod.gongfuClassic:
        preset = BrewingRecipe.gongfuClassic(widget.tea.id, _temperature);
        break;
      case BrewingMethod.gongfuDelicate:
        preset = BrewingRecipe.gongfuDelicate(widget.tea.id, _temperature);
        break;
      case BrewingMethod.bowlAndSpoon:
        preset = BrewingRecipe.bowlAndSpoon(widget.tea.id, _temperature);
        break;
      case BrewingMethod.european:
        preset = BrewingRecipe.european(widget.tea.id, _temperature, _isDelicate);
        break;
      case BrewingMethod.coldBrew:
        preset = BrewingRecipe.coldBrew(widget.tea.id, _isDelicate);
        break;
      case BrewingMethod.thermos:
        preset = BrewingRecipe.thermos(widget.tea.id, _temperature);
        break;
      case BrewingMethod.roomTemp:
        preset = BrewingRecipe.roomTemp(widget.tea.id);
        break;
      case BrewingMethod.frenchPress:
        preset = BrewingRecipe.frenchPress(widget.tea.id, _temperature, _isDelicate);
        break;
      case BrewingMethod.mixed:
        preset = BrewingRecipe.mixed(widget.tea.id, _temperature);
        break;
      case BrewingMethod.custom:
        return;
    }

    setState(() {
      _teaWeight = preset.teaWeightGrams;
      _waterVolume = preset.waterVolumeMl;
      _temperature = preset.temperature;
      _selectedEquipment = preset.equipment;
      _customSteps.clear();
      _customSteps.addAll(preset.steps);
    });
  }

  void _addStep() {
    setState(() {
      _customSteps.add(
        InfusionStep(
          number: _customSteps.length + 1,
          durationSeconds: 30,
          note: '',
        ),
      );
    });
  }

  void _removeStep(int index) {
    setState(() {
      _customSteps.removeAt(index);
      for (var i = 0; i < _customSteps.length; i++) {
        _customSteps[i] = InfusionStep(
          number: i + 1,
          durationSeconds: _customSteps[i].durationSeconds,
          note: _customSteps[i].note,
        );
      }
    });
  }

  void _updateStepDuration(int index, int seconds) {
    setState(() {
      _customSteps[index] = InfusionStep(
        number: _customSteps[index].number,
        durationSeconds: seconds,
        note: _customSteps[index].note,
      );
    });
  }

  BrewingRecipe _buildRecipe() {
    return BrewingRecipe(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Мой рецепт',
      teaId: widget.tea.id,
      method: _selectedMethod,
      teaWeightGrams: _teaWeight,
      waterVolumeMl: _waterVolume,
      temperature: _temperature,
      steps: _customSteps,
      equipment: _selectedEquipment,
      isCustom: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Рецепт: ${widget.tea.name}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === ВЫБОР МЕТОДА ЗАВАРИВАНИЯ ===
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.coffee_maker, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 8),
                        Text('Способ заваривания', style: Theme.of(context).textTheme.titleLarge),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Column(
                      children: [
                        _buildMethodCard(context, '🫖 Пролив (Гунфу)', 'Классика для улунов и пуэров.', BrewingMethod.gongfuClassic, isVisible: !_isDelicate),
                        _buildMethodCard(context, '🧘 Деликатный пролив', 'Для белых и зелёных.', BrewingMethod.gongfuDelicate, isVisible: _isDelicate),
                        _buildMethodCard(context, '🥣 Пиала и ложка', 'Мастерский метод Тайваня.', BrewingMethod.bowlAndSpoon, isVisible: _isDelicate),
                        _buildMethodCard(context, '☕ Европейский настой', 'Одна чашка, один настой.', BrewingMethod.european),
                        _buildMethodCard(context, '🧊 Cold Brew', 'Холодное заваривание 4-8 часов.', BrewingMethod.coldBrew),
                        _buildMethodCard(context, '🌡️ Термос', 'Насыщенный настой за 30-60 минут.', BrewingMethod.thermos),
                        _buildMethodCard(context, '🏠 Комнатная температура', '2-4 часа без холодильника.', BrewingMethod.roomTemp),
                        _buildMethodCard(context, '🫙 Френч-пресс', 'Удобно и практично.', BrewingMethod.frenchPress),
                        _buildMethodCard(context, '🔀 Смешанный метод', 'Горячие проливы + холодное.', BrewingMethod.mixed),
                        _buildMethodCard(context, '⚙️ Свой рецепт', 'Настройте каждый параметр.', BrewingMethod.custom),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // === ПАРАМЕТРЫ ===
            if (_selectedMethod != BrewingMethod.custom) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.tune, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text('Параметры', style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (_selectedEquipment != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            'Посуда: $_selectedEquipment',
                            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey[600]),
                          ),
                        ),

                      _buildIntSlider('Вес чая: $_teaWeight г', 1, 20, _teaWeight, (v) => setState(() => _teaWeight = v)),
                      _buildIntSlider('Объём воды: $_waterVolume мл', 50, 500, _waterVolume, (v) => setState(() => _waterVolume = v)),

                      // ✅ ИСПРАВЛЕНО:
                      // 1. min: 0 (чтобы работало для комнатной t=22 и холодной t=4)
                      // 2. Скрываем ползунок для методов, где температура не важна
                      if (_selectedMethod != BrewingMethod.coldBrew && _selectedMethod != BrewingMethod.roomTemp)
                        _buildIntSlider('Температура: $_temperature °C', 0, 100, _temperature, (v) => setState(() => _temperature = v)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // === ПРОЛИВЫ ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Проливы (${_customSteps.length})', style: Theme.of(context).textTheme.titleMedium),
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  onPressed: _addStep,
                  tooltip: 'Добавить пролив',
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (_customSteps.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Выберите метод выше, чтобы увидеть проливы', style: TextStyle(color: Colors.grey[600])),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _customSteps.length,
                itemBuilder: (context, index) {
                  final step = _customSteps[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text('${step.number}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ),
                      title: Text('Пролив ${step.number}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Slider(
                            value: step.durationSeconds.toDouble(),
                            min: 5,
                            max: _selectedMethod == BrewingMethod.coldBrew || _selectedMethod == BrewingMethod.roomTemp ? 28800 : 300,
                            divisions: _selectedMethod == BrewingMethod.coldBrew || _selectedMethod == BrewingMethod.roomTemp ? 287 : 59,
                            label: _formatDuration(step.durationSeconds),
                            onChanged: (v) => _updateStepDuration(index, v.toInt()),
                          ),
                          if (step.note != null && step.note!.isNotEmpty)
                            Text(step.note!, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeStep(index),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // === КНОПКА ЗАПУСКА ===
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _customSteps.isEmpty
                    ? null
                    : () {
                  final recipe = _buildRecipe();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdvancedTimerScreen(
                        tea: widget.tea,
                        initialRecipe: recipe,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow, size: 28),
                label: Text(
                  _customSteps.isEmpty ? 'Выберите метод' : 'Запустить таймер',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodCard(
      BuildContext context,
      String title,
      String description,
      BrewingMethod method, {
        bool isVisible = true,
      }) {
    if (!isVisible) return const SizedBox.shrink();

    final isSelected = _selectedMethod == method;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedMethod = method);
        _loadPreset(method);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                BrewingRecipe.getMethodIconKey(method) == 'water_drop' ? Icons.water_drop :
                BrewingRecipe.getMethodIconKey(method) == 'restaurant' ? Icons.restaurant :
                BrewingRecipe.getMethodIconKey(method) == 'coffee' ? Icons.coffee :
                BrewingRecipe.getMethodIconKey(method) == 'ac_unit' ? Icons.ac_unit :
                BrewingRecipe.getMethodIconKey(method) == 'thermostat' ? Icons.thermostat :
                BrewingRecipe.getMethodIconKey(method) == 'home' ? Icons.home :
                BrewingRecipe.getMethodIconKey(method) == 'filter' ? Icons.filter :
                BrewingRecipe.getMethodIconKey(method) == 'shuffle' ? Icons.shuffle :
                BrewingRecipe.getMethodIconKey(method) == 'tune' ? Icons.tune : Icons.coffee_maker,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildIntSlider(String label, int min, int max, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: max - min,
          label: value.toString(),
          onChanged: (v) => onChanged(v.toInt()),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    if (seconds >= 3600) {
      final hours = seconds ~/ 3600;
      return '$hours ч';
    }
    if (seconds >= 60) {
      final min = seconds ~/ 60;
      final sec = seconds % 60;
      return sec > 0 ? '$min мин $sec сек' : '$min мин';
    }
    return '$seconds сек';
  }
}