import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:parcel_mate/core/config/app_config.dart';

class CitiesService {
  static final CitiesService _instance = CitiesService._internal();
  factory CitiesService() => _instance;
  CitiesService._internal();

  /// Default list of cities to use as seed data or fallback
  static const List<String> defaultCities = [
    'தேன்காசி (Tenkasi)',
    'திருநெல்வேலி (Tirunelveli)',
    'சென்னை (Chennai)',
    'பெங்களூரு (Bangalore)',
    'கோயம்புத்தூர் (Coimbatore)',
    'சேலம் (Salem)',
    'மதுரை (Madurai)',
    'கடையநல்லூர் (Kadayanallur)',
    'திருச்சி (Trichy)',
  ];

  List<String> _cities = List.from(defaultCities);
  List<String> get cities => _cities;

  List<Map<String, String>> _citiesDetailed = [];
  List<Map<String, String>> get citiesDetailed => _citiesDetailed;

  Future<void> addCity(String title) async {
    final newId = _generateCityId(title);
    
    // Check if it already exists
    if (_citiesDetailed.any((c) => c['id'] == newId)) {
      throw Exception('City with this ID/Name already exists.');
    }

    final newCity = {'id': newId, 'title': title};
    _citiesDetailed.add(newCity);
    _cities.add(title);

    if (AppConfig.isFirebaseAvailable) {
      final docRef = FirebaseFirestore.instance.collection('master data').doc('cities');
      await docRef.update({
        'cities': FieldValue.arrayUnion([newCity]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> updateCity(String id, String newTitle) async {
    final index = _citiesDetailed.indexWhere((c) => c['id'] == id);
    if (index == -1) {
      throw Exception('City not found.');
    }

    final oldCity = _citiesDetailed[index];
    final newCity = {'id': id, 'title': newTitle};
    
    _citiesDetailed[index] = newCity;
    final titleIndex = _cities.indexOf(oldCity['title']!);
    if (titleIndex != -1) {
      _cities[titleIndex] = newTitle;
    }

    if (AppConfig.isFirebaseAvailable) {
      final docRef = FirebaseFirestore.instance.collection('master data').doc('cities');
      await docRef.set({
        'cities': _citiesDetailed,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> deleteCity(String id) async {
    final index = _citiesDetailed.indexWhere((c) => c['id'] == id);
    if (index == -1) {
      throw Exception('City not found.');
    }

    final cityToRemove = _citiesDetailed[index];
    _citiesDetailed.removeAt(index);
    _cities.remove(cityToRemove['title']);

    if (AppConfig.isFirebaseAvailable) {
      final docRef = FirebaseFirestore.instance.collection('master data').doc('cities');
      await docRef.set({
        'cities': _citiesDetailed,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Helper to generate a clean lowercase ID from a city name (e.g. "தேன்காசி (Tenkasi)" -> "tenkasi")
  String _generateCityId(String city) {
    final regExp = RegExp(r'\(([^)]+)\)');
    final match = regExp.firstMatch(city);
    if (match != null && match.groupCount >= 1) {
      return match.group(1)!.trim().toLowerCase();
    }
    return city.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  /// Fetch cities from Firestore and seed if the collection/document is missing or needs migration.
  Future<void> initialize() async {
    // Generate default detailed list
    _citiesDetailed = defaultCities.map((city) => {
      'id': _generateCityId(city),
      'title': city,
    }).toList();

    if (AppConfig.isFirebaseAvailable) {
      try {
        final docRef = FirebaseFirestore.instance.collection('master data').doc('cities');
        final docSnapshot = await docRef.get();

        bool needsPush = false;
        if (!docSnapshot.exists) {
          needsPush = true;
        } else {
          final data = docSnapshot.data();
          if (data != null && data['cities'] != null) {
            final List<dynamic> citiesList = data['cities'];
            // Check if any element doesn't have the 'title' field or 'id' field (needs migration)
            if (citiesList.isEmpty || 
                (citiesList.first is Map && 
                 (!(citiesList.first as Map).containsKey('title') || !(citiesList.first as Map).containsKey('id')))) {
              needsPush = true;
            }
          } else {
            needsPush = true;
          }
        }

        if (needsPush) {
          // Document does not exist or needs migration, upload/seed default cities data using a for loop
          final List<Map<String, dynamic>> cityMaps = [];
          for (final city in defaultCities) {
            cityMaps.add({
              'id': _generateCityId(city),
              'title': city,
            });
          }
          await docRef.set({
            'cities': cityMaps,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          _cities = List.from(defaultCities);
          debugPrint('🟢 [CitiesService] Successfully seeded/updated cities in Firestore (master data/cities) with title & id format.');
        } else {
          // Document exists and is formatted correctly, retrieve the data
          final data = docSnapshot.data();
          if (data != null && data['cities'] != null) {
            final List<dynamic> citiesList = data['cities'];
            final List<String> parsedTitles = [];
            final List<Map<String, String>> parsedDetailed = [];

            for (final item in citiesList) {
              if (item is Map) {
                final String id = item['id']?.toString() ?? '';
                final String title = item['title']?.toString() ?? '';
                if (title.isNotEmpty) {
                  parsedTitles.add(title);
                  parsedDetailed.add({
                    'id': id.isNotEmpty ? id : _generateCityId(title),
                    'title': title,
                  });
                }
              }
            }

            if (parsedTitles.isNotEmpty) {
              _cities = parsedTitles;
              _citiesDetailed = parsedDetailed;
              debugPrint('🟢 [CitiesService] Successfully loaded cities from Firestore: $_cities');
            } else {
              _cities = List.from(defaultCities);
            }
          } else {
            _cities = List.from(defaultCities);
          }
        }
      } catch (e) {
        debugPrint('🔴 [CitiesService] Failed to fetch/seed cities from Firestore: $e');
        _cities = List.from(defaultCities);
      }
    } else {
      debugPrint('ℹ️ [CitiesService] Firebase not available. Using In-Memory default cities list.');
      _cities = List.from(defaultCities);
    }
  }
}
