import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/WeatherModel.dart';

class DatabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all favorite cities for current user
  Future<List<CityModel>> getFavoriteCities() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      final response = await _supabase
          .from('favorite_cities')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((city) => CityModel(
        id: city['id'],
        name: city['city_name'],
        lat: city['lat'],
        lon: city['lon'],
      ))
          .toList();
    } catch (e) {
      throw Exception('Error fetching favorite cities: ${e.toString()}');
    }
  }

  // Add city to favorites
  Future<void> addFavoriteCity(CityModel city) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      await _supabase.from('favorite_cities').insert({
        'user_id': userId,
        'city_name': city.name,
        'lat': city.lat,
        'lon': city.lon,
      });
    } catch (e) {
      throw Exception('Error adding favorite city: ${e.toString()}');
    }
  }

  // Remove city from favorites
  Future<void> removeFavoriteCity(String cityId) async {
    try {
      await _supabase
          .from('favorite_cities')
          .delete()
          .eq('id', cityId);
    } catch (e) {
      throw Exception('Error removing favorite city: ${e.toString()}');
    }
  }

  // Check if city is in favorites
  Future<bool> isCityFavorite(String cityName) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      final response = await _supabase
          .from('favorite_cities')
          .select()
          .eq('user_id', userId)
          .eq('city_name', cityName)
          .maybeSingle();

      return response != null;
    } catch (e) {
      return false;
    }
  }
}