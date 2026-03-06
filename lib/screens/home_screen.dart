import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../blocs/weather_bloc/weather_bloc.dart';
import '../blocs/weather_bloc/weather_event.dart';
import '../blocs/weather_bloc/weather_state.dart';
import '../blocs/auth_bloc/auth_bloc.dart';
import '../blocs/auth_bloc/auth_event.dart';
import '../models/weather_model.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<WeatherBloc>().add(
      const FetchWeatherByCity(cityName: 'Dubai'),
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _searchWeather() {
    if (_cityController.text.trim().isNotEmpty) {
      context.read<WeatherBloc>().add(
        FetchWeatherByCity(cityName: _cityController.text.trim()),
      );
      FocusScope.of(context).unfocus();
    }
  }

  void _logout() {
    context.read<AuthBloc>().add(LogoutRequested());
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  List<Color> _getBackgroundGradient(String mainCondition) {
    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return [
          const Color(0xFF2980B9),
          const Color(0xFF6DD5FA),
          const Color(0xFFFFFFFF),
        ];
      case 'clouds':
        return [const Color(0xFF8e9eab), const Color(0xFFeef2f3)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF373B44), const Color(0xFF4286f4)];
      case 'thunderstorm':
        return [const Color(0xFF141E30), const Color(0xFF243B55)];
      case 'snow':
        return [const Color(0xFFE0EAFC), const Color(0xFFCFDEF3)];
      default:
        return [const Color(0xFF1E3C72), const Color(0xFF2A5298)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) {
        List<Color> gradientColors = [
          const Color(0xFF1E3C72),
          const Color(0xFF2A5298),
        ];
        if (state is WeatherLoaded) {
          gradientColors = _getBackgroundGradient(state.weather.mainCondition);
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: _logout,
              ),
            ],
          ),
          body: AnimatedContainer(
            duration: const Duration(seconds: 1),
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: TextField(
                            controller: _cityController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search city...',
                              hintStyle: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(18),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.white70,
                              ),
                            ),
                            onSubmitted: (_) => _searchWeather(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    Expanded(child: _buildWeatherContent(state)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeatherContent(WeatherState state) {
    if (state is WeatherInitial || state is WeatherLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    } else if (state is WeatherLoaded) {
      final weather = state.weather;
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              weather.cityName,
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            if (weather.icon.isNotEmpty)
              CachedNetworkImage(
                imageUrl:
                    'https://openweathermap.org/img/wn/${weather.icon}@4x.png',
                width: 150,
                height: 150,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(color: Colors.white),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.error, color: Colors.white),
              )
            else
              const Icon(
                Icons.wb_cloudy_outlined,
                size: 120,
                color: Colors.white,
              ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.round()}',
                  style: const TextStyle(
                    fontSize: 110,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 15.0),
                  child: Text(
                    '°C',
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            Text(
              weather.description.toUpperCase(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.9),
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 40),

            ClipRRect(
              borderRadius: BorderRadius.circular(24.0),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24.0,
                    horizontal: 16.0,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24.0),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeatherStat(
                        Icons.water_drop_outlined,
                        'Humidity',
                        '${weather.humidity}%',
                      ),
                      _buildDivider(),
                      _buildWeatherStat(
                        Icons.air,
                        'Wind',
                        '${weather.windSpeed} m/s',
                      ),
                      _buildDivider(),
                      _buildWeatherStat(
                        Icons.thermostat_outlined,
                        'Feels Like',
                        '${weather.feelsLike.round()}°',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      );
    } else if (state is WeatherError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              state.message,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildWeatherStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }
}
