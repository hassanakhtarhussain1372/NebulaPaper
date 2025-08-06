import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class Wallpaper {
  final String id;
  final String url;
  final String description;

  Wallpaper({required this.id, required this.url, required this.description});

  factory Wallpaper.fromJson(Map<String, dynamic> json) {
    return Wallpaper(
      id: json['id'].toString(),
      url: json['src']['large'],
      description: json['alt'] ?? 'No description',
    );
  }
}

class WallpaperController extends GetxController {
  var wallpapers = <Wallpaper>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var error = ''.obs;
  var currentPage = 1.obs;
  String currentQuery = '';

  Future<void> fetchWallpapers({String query = '', bool loadMore = false}) async {
    if (isLoading.value || (loadMore && isLoadingMore.value)) return;

    if (!loadMore) {
      isLoading.value = true;
      wallpapers.clear();
      currentPage.value = 1;
      currentQuery = query;
    } else {
      isLoadingMore.value = true;
    }

    const apiKey = 'IQmgOn0V1T18ymPLHB94EGU8jOr0BFk53UELGGZzIcnDOavlyWBryrCG'; // Replace with your Pexels API key
    const categories = ['nature', 'abstract', 'city', 'animals', 'space'];
    const perPage = 20;

    try {
      if (query.isNotEmpty) {
        // Handle search query
        final response = await http.get(
          Uri.parse(
              'https://api.pexels.com/v1/search?query=$query&per_page=$perPage&page=${currentPage.value}'),
          headers: {'Authorization': apiKey},
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final photos = data['photos'] as List;
          final newWallpapers = photos.map((json) => Wallpaper.fromJson(json)).toList();
          if (loadMore) {
            wallpapers.addAll(newWallpapers);
          } else {
            wallpapers.value = newWallpapers;
          }
        } else {
          error.value = 'Failed to load wallpapers';
        }
      } else {
        // Fetch mixed wallpapers from multiple categories
        final List<Wallpaper> mixedWallpapers = [];
        final category = categories[currentPage.value % categories.length];
        final response = await http.get(
          Uri.parse(
              'https://api.pexels.com/v1/search?query=$category&per_page=$perPage&page=${currentPage.value}'),
          headers: {'Authorization': apiKey},
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final photos = data['photos'] as List;
          mixedWallpapers.addAll(photos.map((json) => Wallpaper.fromJson(json)).toList());
          if (loadMore) {
            wallpapers.addAll(mixedWallpapers..shuffle());
          } else {
            wallpapers.value = mixedWallpapers..shuffle();
          }
        } else {
          error.value = 'Failed to load $category wallpapers';
        }
      }

      if (loadMore) {
        currentPage.value++;
      }
    } catch (e) {
      error.value = 'Error: $e';
    }

    isLoading.value = false;
    isLoadingMore.value = false;
  }
}