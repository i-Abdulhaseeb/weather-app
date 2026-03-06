import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherRepository {
  final String _apiKey = '216de79cd755085edfb7da9139ebb3e5';
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> fetchWeather(double lat, double lon) async {
    final url =
        '$_baseUrl/weather?lat=$lat&lon=$lon&units=metric&appid=$_apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Weather.fromJson(json);
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<Weather> fetchWeatherByCity(String cityName) async {
    final url = '$_baseUrl/weather?q=$cityName&units=metric&appid=$_apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Weather.fromJson(json);
    } else {
      throw Exception('Failed to load weather data for city');
    }
  }
}
