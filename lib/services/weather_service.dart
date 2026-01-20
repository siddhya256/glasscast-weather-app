import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../models/WeatherModel.dart';

class WeatherService {
  final String _apiKey = EnvConfig.openWeatherApiKey;
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  final String _geoUrl = 'https://api.openweathermap.org/geo/1.0';

  // Fetch current weather by city name
  Future<WeatherModel> getCurrentWeather(String cityName, {bool isCelsius = true}) async {
    final units = isCelsius ? 'metric' : 'imperial';
    final url = '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=$units';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('City not found');
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: ${e.toString()}');
    }
  }

  // Fetch current weather by coordinates
  Future<WeatherModel> getCurrentWeatherByCoords(
      double lat,
      double lon,
      {bool isCelsius = true}
      ) async {
    final units = isCelsius ? 'metric' : 'imperial';
    final url = '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=$units';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: ${e.toString()}');
    }
  }

  // Fetch 5-day forecast
  Future<List<ForecastModel>> getForecast(String cityName, {bool isCelsius = true}) async {
    final units = isCelsius ? 'metric' : 'imperial';
    final url = '$_baseUrl/forecast?q=$cityName&appid=$_apiKey&units=$units';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecastList = data['list'];

        // Group forecasts by day and get one forecast per day
        Map<String, ForecastModel> dailyForecasts = {};

        for (var item in forecastList) {
          final forecast = ForecastModel.fromJson(item);
          final dateKey = '${forecast.dateTime.year}-${forecast.dateTime.month}-${forecast.dateTime.day}';

          // Take the midday forecast (12:00 PM) for each day
          if (forecast.dateTime.hour == 12 || !dailyForecasts.containsKey(dateKey)) {
            dailyForecasts[dateKey] = forecast;
          }
        }

        // Return only 5 days
        return dailyForecasts.values.take(5).toList();
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: ${e.toString()}');
    }
  }

  // Search cities
  Future<List<CityModel>> searchCities(String query) async {
    final url = '$_geoUrl/direct?q=$query&limit=5&appid=$_apiKey';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((city) => CityModel.fromJson(city)).toList();
      } else {
        throw Exception('Failed to search cities');
      }
    } catch (e) {
      throw Exception('Error searching cities: ${e.toString()}');
    }
  }

  // Get weather icon URL
  String getIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}