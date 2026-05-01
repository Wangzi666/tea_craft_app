// lib/models/tea_model.dart

/// 🍵 Категория чая
enum TeaCategory {
  white,
  green,
  yellow,
  oolong,
  red,
  puErh,
  dark,
  flower,
  blended,
  herb,
}

/// 💪 Крепость настоя
enum TeaStrength {
  light,
  medium,
  strong,
}

/// ⚡ Энергетический эффект
enum TeaEnergy {
  low,
  mild,
  moderate,
  high,
}

/// 🎨 Цвет настоя
enum TeaColor {
  clear,
  yellowGreen,
  amber,
  redBrown,
  darkChocolate,
}

/// 👅 Вкусовой профиль
enum TeaTaste {
  fresh,
  floral,
  fruity,
  sweet,
  earthy,
  spicy,
  sour,
  bitter,
}

/// 👃 Ароматический профиль
enum TeaAroma {
  floral,
  fresh,
  fruity,
  earthy,
  spicy,
  herb,
}

/// 🍃 Модель чая
class TeaModel {
  final String id;
  final String name;
  final String nameOriginal;
  final TeaCategory category;
  final String description;
  final String region;
  final int recommendedTemp;
  final int recommendedTime;
  final TeaStrength strength;
  final TeaEnergy energy;
  final TeaColor color;
  final TeaTaste taste;
  final TeaAroma aroma;
  final String? period;
  final String? history;
  final String? style; // для улунов: 'light' / 'dark'

  TeaModel({
    required this.id,
    required this.name,
    required this.nameOriginal,
    required this.category,
    required this.description,
    required this.region,
    required this.recommendedTemp,
    required this.recommendedTime,
    required this.strength,
    required this.energy,
    required this.color,
    required this.taste,
    required this.aroma,
    this.period,
    this.history,
    this.style,
  });

  /// 🔁 Копия с изменениями (для immutable updates)
  TeaModel copyWith({
    String? id,
    String? name,
    String? nameOriginal,
    TeaCategory? category,
    String? description,
    String? region,
    int? recommendedTemp,
    int? recommendedTime,
    TeaStrength? strength,
    TeaEnergy? energy,
    TeaColor? color,
    TeaTaste? taste,
    TeaAroma? aroma,
    String? period,
    String? history,
    String? style,
  }) {
    return TeaModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameOriginal: nameOriginal ?? this.nameOriginal,
      category: category ?? this.category,
      description: description ?? this.description,
      region: region ?? this.region,
      recommendedTemp: recommendedTemp ?? this.recommendedTemp,
      recommendedTime: recommendedTime ?? this.recommendedTime,
      strength: strength ?? this.strength,
      energy: energy ?? this.energy,
      color: color ?? this.color,
      taste: taste ?? this.taste,
      aroma: aroma ?? this.aroma,
      period: period ?? this.period,
      history: history ?? this.history,
      style: style ?? this.style,
    );
  }
}