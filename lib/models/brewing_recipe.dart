// lib/models/brewing_recipe.dart
// ⚠️ Этот файл НЕ должен импортировать flutter/material.dart!

class InfusionStep {
  final int number;
  final int durationSeconds;
  final String? note;

  InfusionStep({
    required this.number,
    required this.durationSeconds,
    this.note,
  });

  String get durationText {
    if (durationSeconds < 60) return '${durationSeconds} сек';
    final min = durationSeconds ~/ 60;
    final sec = durationSeconds % 60;
    return sec > 0 ? '$min мин $sec сек' : '$min мин';
  }
}

enum BrewingMethod {
  gongfuClassic,
  gongfuDelicate,
  bowlAndSpoon,
  european,
  coldBrew,
  thermos,
  roomTemp,
  frenchPress,
  mixed,
  custom,
}

class BrewingRecipe {
  final String id;
  final String name;
  final String teaId;
  final BrewingMethod method;
  final int teaWeightGrams;
  final int waterVolumeMl;
  final int temperature;
  final List<InfusionStep> steps;
  final String? description;
  final String? author;
  final bool isCustom;
  final DateTime? createdAt;
  final String? equipment;

  BrewingRecipe({
    required this.id,
    required this.name,
    required this.teaId,
    required this.method,
    required this.teaWeightGrams,
    required this.waterVolumeMl,
    required this.temperature,
    required this.steps,
    this.description,
    this.author,
    this.isCustom = false,
    this.createdAt,
    this.equipment,
  });

  int get totalInfusions => steps.length;
  int get totalBrewingTime => steps.fold(0, (sum, step) => sum + step.durationSeconds);

  // === ПРЕСЕТЫ ===

  static BrewingRecipe gongfuClassic(String teaId, int baseTemp) {
    return BrewingRecipe(
      id: 'gongfu_classic_$teaId',
      name: 'Гунфу Ча (классика)',
      teaId: teaId,
      method: BrewingMethod.gongfuClassic,
      teaWeightGrams: 7,
      waterVolumeMl: 100,
      temperature: baseTemp,
      equipment: 'Гайвань 100-150 мл',
      steps: [
        InfusionStep(number: 1, durationSeconds: 10, note: 'быстро слить, промыть'),
        InfusionStep(number: 2, durationSeconds: 15, note: ''),
        InfusionStep(number: 3, durationSeconds: 25, note: ''),
        InfusionStep(number: 4, durationSeconds: 40, note: ''),
        InfusionStep(number: 5, durationSeconds: 60, note: ''),
      ],
      description: 'Классический метод проливов. До 12 заварок.',
    );
  }

  static BrewingRecipe gongfuDelicate(String teaId, int baseTemp) {
    final temp = baseTemp > 85 ? 85 : baseTemp;
    return BrewingRecipe(
      id: 'gongfu_delicate_$teaId',
      name: 'Гунфу (деликатный)',
      teaId: teaId,
      method: BrewingMethod.gongfuDelicate,
      teaWeightGrams: 5,
      waterVolumeMl: 100,
      temperature: temp,
      equipment: 'Тонкостенная гайвань или фарфор',
      steps: [
        InfusionStep(number: 1, durationSeconds: 20, note: 'первый настой'),
        InfusionStep(number: 2, durationSeconds: 30, note: ''),
        InfusionStep(number: 3, durationSeconds: 45, note: ''),
        InfusionStep(number: 4, durationSeconds: 60, note: ''),
        InfusionStep(number: 5, durationSeconds: 90, note: ''),
      ],
      description: 'Мягкий пролив для тонких чаёв.',
    );
  }

  static BrewingRecipe bowlAndSpoon(String teaId, int baseTemp) {
    return BrewingRecipe(
      id: 'bowl_spoon_$teaId',
      name: 'Пиала и ложка (мастер)',
      teaId: teaId,
      method: BrewingMethod.bowlAndSpoon,
      teaWeightGrams: 4,
      waterVolumeMl: 150,
      temperature: baseTemp > 80 ? 80 : baseTemp,
      equipment: 'Широкая пиала + китайская ложка',
      steps: [
        InfusionStep(number: 1, durationSeconds: 40, note: 'листья погружаем, не льём воду'),
        InfusionStep(number: 2, durationSeconds: 60, note: 'разливаем ложкой'),
        InfusionStep(number: 3, durationSeconds: 90, note: ''),
        InfusionStep(number: 4, durationSeconds: 120, note: ''),
      ],
      description: 'Мастерский метод Тайваня. Требует сноровки.',
      author: 'Тайваньская чайная школа',
    );
  }

  static BrewingRecipe european(String teaId, int baseTemp, bool isDelicate) {
    final temp = isDelicate ? (baseTemp > 85 ? 85 : baseTemp) : baseTemp;
    final time = isDelicate ? 120 : 180;
    return BrewingRecipe(
      id: 'european_$teaId',
      name: 'Европейский настой',
      teaId: teaId,
      method: BrewingMethod.european,
      teaWeightGrams: 3,
      waterVolumeMl: 250,
      temperature: temp,
      equipment: 'Заварник 250-300 мл',
      steps: [
        InfusionStep(number: 1, durationSeconds: time, note: 'один долгий настой'),
      ],
      description: 'Просто и привычно: одна чашка, один настой.',
    );
  }

  static BrewingRecipe coldBrew(String teaId, bool isDelicate) {
    final hours = isDelicate ? 6 : 4;
    return BrewingRecipe(
      id: 'coldbrew_$teaId',
      name: 'Cold Brew (холодный)',
      teaId: teaId,
      method: BrewingMethod.coldBrew,
      teaWeightGrams: isDelicate ? 2 : 3,
      waterVolumeMl: 300,
      temperature: 4,
      equipment: 'Стеклянный кувшин с крышкой',
      steps: [
        InfusionStep(number: 1, durationSeconds: hours * 3600, note: '${hours} часов в холодильнике'),
      ],
      description: 'Холодная экстракция: мягкий сладкий вкус без горечи.',
    );
  }

  static BrewingRecipe thermos(String teaId, int baseTemp) {
    return BrewingRecipe(
      id: 'thermos_$teaId',
      name: 'Термос (настой)',
      teaId: teaId,
      method: BrewingMethod.thermos,
      teaWeightGrams: 5,
      waterVolumeMl: 500,
      temperature: baseTemp,
      equipment: 'Термос 500 мл',
      steps: [
        InfusionStep(number: 1, durationSeconds: 1800, note: '30-60 минут, затем процедить'),
      ],
      description: 'Насыщенный глубокий настой. Идеально для выдержанных чаёв.',
    );
  }

  static BrewingRecipe roomTemp(String teaId) {
    return BrewingRecipe(
      id: 'roomtemp_$teaId',
      name: 'Комнатная температура',
      teaId: teaId,
      method: BrewingMethod.roomTemp,
      teaWeightGrams: 3,
      waterVolumeMl: 300,
      temperature: 22,
      equipment: 'Любая посуда',
      steps: [
        InfusionStep(number: 1, durationSeconds: 7200, note: '2-4 часа при комнатной температуре'),
      ],
      description: '«Живой» цветочный вкус. Проще чем Cold Brew.',
    );
  }

  static BrewingRecipe frenchPress(String teaId, int baseTemp, bool isDelicate) {
    final temp = isDelicate ? (baseTemp > 85 ? 85 : baseTemp) : baseTemp;
    return BrewingRecipe(
      id: 'frenchpress_$teaId',
      name: 'Френч-пресс',
      teaId: teaId,
      method: BrewingMethod.frenchPress,
      teaWeightGrams: 4,
      waterVolumeMl: 350,
      temperature: temp,
      equipment: 'Френч-пресс 350 мл',
      steps: [
        InfusionStep(number: 1, durationSeconds: isDelicate ? 120 : 180, note: 'опустить поршень после настаивания'),
      ],
      description: 'Удобно и практично.',
    );
  }

  static BrewingRecipe mixed(String teaId, int baseTemp) {
    return BrewingRecipe(
      id: 'mixed_$teaId',
      name: 'Смешанный метод',
      teaId: teaId,
      method: BrewingMethod.mixed,
      teaWeightGrams: 6,
      waterVolumeMl: 200,
      temperature: baseTemp,
      equipment: 'Гайвань + кувшин',
      steps: [
        InfusionStep(number: 1, durationSeconds: 30, note: 'горячий пролив #1'),
        InfusionStep(number: 2, durationSeconds: 45, note: 'горячий пролив #2'),
        InfusionStep(number: 3, durationSeconds: 14400, note: 'залить холодной водой, 4 часа в холодильнике'),
      ],
      description: 'Уникальный гибрид: горячая + холодная экстракция.',
    );
  }

  static BrewingRecipe custom(String teaId, int baseTemp) {
    return BrewingRecipe(
      id: 'custom_$teaId',
      name: 'Мой рецепт',
      teaId: teaId,
      method: BrewingMethod.custom,
      teaWeightGrams: 5,
      waterVolumeMl: 150,
      temperature: baseTemp,
      equipment: 'На ваш выбор',
      steps: [
        InfusionStep(number: 1, durationSeconds: 30, note: ''),
      ],
      description: 'Настройте каждый параметр под свой вкус.',
      isCustom: true,
      createdAt: DateTime.now(),
    );
  }

  // === ВСПОМОГАТЕЛЬНЫЕ МЕТОДЫ (без Flutter) ===

  static bool isDelicateTea(String categoryId) {
    return categoryId == 'white' || categoryId == 'green' || categoryId == 'yellow';
  }

  // Возвращаем строку-ключ иконки (не IconData!)
  static String getMethodIconKey(BrewingMethod method) {
    switch (method) {
      case BrewingMethod.gongfuClassic:
      case BrewingMethod.gongfuDelicate:
        return 'water_drop';
      case BrewingMethod.bowlAndSpoon:
        return 'restaurant';
      case BrewingMethod.european:
        return 'coffee';
      case BrewingMethod.coldBrew:
        return 'ac_unit';
      case BrewingMethod.thermos:
        return 'thermostat';
      case BrewingMethod.roomTemp:
        return 'home';
      case BrewingMethod.frenchPress:
        return 'filter';
      case BrewingMethod.mixed:
        return 'shuffle';
      case BrewingMethod.custom:
        return 'tune';
    }
  }

  static String getMethodEmoji(BrewingMethod method) {
    switch (method) {
      case BrewingMethod.gongfuClassic: return '🫖';
      case BrewingMethod.gongfuDelicate: return '🧘';
      case BrewingMethod.bowlAndSpoon: return '🥣';
      case BrewingMethod.european: return '☕';
      case BrewingMethod.coldBrew: return '🧊';
      case BrewingMethod.thermos: return '🌡️';
      case BrewingMethod.roomTemp: return '🏠';
      case BrewingMethod.frenchPress: return '🫙';
      case BrewingMethod.mixed: return '🔀';
      case BrewingMethod.custom: return '⚙️';
    }
  }
}