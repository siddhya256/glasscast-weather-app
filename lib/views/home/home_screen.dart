import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/weather_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../../widgets/glass_container.dart';
import '../search/city_search_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WeatherViewModel>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final weatherViewModel = Provider.of<WeatherViewModel>(context);
    final settingsViewModel = Provider.of<SettingsViewModel>(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0F3460),
              const Color(0xFF16213E),
              const Color(0xFF1A1A2E),
            ],
          ),
        ),
        child: SafeArea(
          child: weatherViewModel.isLoading && weatherViewModel.currentWeather == null
              ? const Center(
            child: CircularProgressIndicator(color: Colors.white),
          )
              : RefreshIndicator(
            onRefresh: () => weatherViewModel.refreshWeather(),
            color: Colors.white,
            backgroundColor: const Color(0xFF16213E),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Header
                  _buildHeader(context, weatherViewModel),

                  const SizedBox(height: 30),

                  // Current Weather
                  if (weatherViewModel.currentWeather != null)
                    _buildCurrentWeather(weatherViewModel, settingsViewModel),

                  const SizedBox(height: 30),

                  // 5-Day Forecast
                  if (weatherViewModel.forecast.isNotEmpty)
                    _buildForecast(weatherViewModel, settingsViewModel),

                  // Error Message
                  if (weatherViewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        weatherViewModel.errorMessage!,
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WeatherViewModel viewModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                viewModel.selectedCity,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            GlassContainer(
              padding: const EdgeInsets.all(12),
              child: IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CitySearchScreen()),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            GlassContainer(
              padding: const EdgeInsets.all(12),
              child: IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentWeather(WeatherViewModel viewModel, SettingsViewModel settings) {
    final weather = viewModel.currentWeather!;
    final unit = settings.isCelsius ? '°C' : '°F';

    return GlassContainer(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(
            DateFormat('EEEE, MMM d').format(weather.dateTime),
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // Weather Icon
          Image.network(
            'https://openweathermap.org/img/wn/${weather.icon}@4x.png',
            height: 120,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.cloud,
              size: 120,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          // Temperature
          Text(
            '${weather.temperature.round()}$unit',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // Description
          Text(
            weather.description.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 18,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 24),

          // High/Low
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'H: ${weather.tempMax.round()}$unit',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 20),
              Text(
                'L: ${weather.tempMin.round()}$unit',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForecast(WeatherViewModel viewModel, SettingsViewModel settings) {
    final unit = settings.isCelsius ? '°C' : '°F';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 16),
          child: Text(
            '5-DAY FORECAST',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        ...viewModel.forecast.map((forecast) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Day
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('EEE').format(forecast.dateTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // Icon
                  Image.network(
                    'https://openweathermap.org/img/wn/${forecast.icon}@2x.png',
                    width: 50,
                    height: 50,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.cloud,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Description
                  Expanded(
                    flex: 3,
                    child: Text(
                      forecast.description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // Temperature
                  Text(
                    '${forecast.tempMax.round()}° / ${forecast.tempMin.round()}$unit',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}