import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/weather_repository.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRepository weatherRepository;

  WeatherBloc({required this.weatherRepository}) : super(WeatherInitial()) {
    on<FetchWeatherByCoordinates>(_onFetchWeatherByCoordinates);
    on<FetchWeatherByCity>(_onFetchWeatherByCity);
  }

  Future<void> _onFetchWeatherByCoordinates(
    FetchWeatherByCoordinates event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final weather = await weatherRepository.fetchWeather(
        event.lat,
        event.lon,
      );
      emit(WeatherLoaded(weather: weather));
    } catch (e) {
      emit(
        WeatherError(
          message: 'Failed to fetch weather. Check your connection.',
        ),
      );
    }
  }

  Future<void> _onFetchWeatherByCity(
    FetchWeatherByCity event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final weather = await weatherRepository.fetchWeatherByCity(
        event.cityName,
      );
      emit(WeatherLoaded(weather: weather));
    } catch (e) {
      emit(WeatherError(message: 'City not found or failed to fetch.'));
    }
  }
}
