class Weather {
  final String cityName;
  final String mainCondition;
  final String description;
  final String icon;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;

  Weather({
    required this.cityName,
    required this.mainCondition,
    required this.description,
    required this.icon,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'] ?? '',
      mainCondition: (json['weather'] as List).isNotEmpty
          ? json['weather'][0]['main']
          : '',
      description: (json['weather'] as List).isNotEmpty
          ? json['weather'][0]['description']
          : '',
      icon: (json['weather'] as List).isNotEmpty
          ? json['weather'][0]['icon']
          : '',
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      tempMin: (json['main']['temp_min'] ?? 0).toDouble(),
      tempMax: (json['main']['temp_max'] ?? 0).toDouble(),
      humidity: json['main']['humidity'] as int? ?? 0,
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
    );
  }
}
