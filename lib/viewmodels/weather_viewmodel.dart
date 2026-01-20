import 'package:flutter/material.dart';
import '../models/WeatherModel.dart';
import '../services/weather_service.dart';
import '../services/database_service.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();
  final DatabaseService _databaseService = DatabaseService();

  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  List<CityModel> _favoriteCities = [];
  List<CityModel> _searchResults = [];

  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;
  String _selectedCity = 'London';
  bool _isCelsius = true;

  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  List<CityModel> get favoriteCities => _favoriteCities;
  List<CityModel> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  String get selectedCity => _selectedCity;
  bool get isCelsius => _isCelsius;

  // Load initial data
  Future<void> initialize() async {
    await loadFavoriteCities();
    await fetchWeather(_selectedCity);
  }

  // Fetch weather for a city
  Future<void> fetchWeather(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    _selectedCity = cityName;
    notifyListeners();

    try {
      _currentWeather = await _weatherService.getCurrentWeather(cityName, isCelsius: _isCelsius);
      _forecast = await _weatherService.getForecast(cityName, isCelsius: _isCelsius);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh weather data
  Future<void> refreshWeather() async {
    await fetchWeather(_selectedCity);
  }

  // Search cities
  Future<void> searchCities(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _weatherService.searchCities(query);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // Load favorite cities
  Future<void> loadFavoriteCities() async {
    try {
      _favoriteCities = await _databaseService.getFavoriteCities();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
  }

  // Add city to favorites
  Future<void> addToFavorites(CityModel city) async {
    try {
      await _databaseService.addFavoriteCity(city);
      await loadFavoriteCities();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
  }

  // Remove city from favorites
  Future<void> removeFromFavorites(String cityId) async {
    try {
      await _databaseService.removeFavoriteCity(cityId);
      await loadFavoriteCities();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    }
  }

  // Check if city is favorite
  Future<bool> isFavorite(String cityName) async {
    return await _databaseService.isCityFavorite(cityName);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void setTemperatureUnit(bool celsius) {
    _isCelsius = celsius;
    notifyListeners();
    fetchWeather(_selectedCity);
  }
}