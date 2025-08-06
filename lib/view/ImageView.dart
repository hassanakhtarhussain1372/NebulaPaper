import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:wallapp/Controllers/WallpaperController.dart';

class ImageView extends StatelessWidget {
  final Wallpaper wallpaper;

  const ImageView({super.key, required this.wallpaper});

  Future<void> saveImageToGallery(
    BuildContext context,
    String imageUrl,
    String fileName,
  ) async {
    try {
      // Download image data
      var response = await Dio().get(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      // Get path to Pictures directory
      final String dir = '/storage/emulated/0/Pictures/Wallpapers';
      final File file = File('$dir/$fileName.jpg');

      // Create the directory if it doesn't exist
      await Directory(dir).create(recursive: true);

      // Save the file
      await file.writeAsBytes(response.data);

      // Show snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Image saved Gallery',style: TextStyle(color: Colors.black),),
          backgroundColor: Colors.white,
        ),
      );

      print('Image saved to $dir/$fileName.jpg');
    } catch (e) {
      print('Error saving image: $e');

      // Show error snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save image'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: const Text('Wallpaper')),
        body: Stack(
          children: [
            CachedNetworkImage(
              imageUrl: wallpaper.url,
              fit: BoxFit.cover,
              height: double.infinity,
              width: double.infinity,
              placeholder:
                  (context, url) =>
                      const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  Text(
                    wallpaper.description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                 Container(
  decoration: BoxDecoration(
   color: Colors.black,
    borderRadius: BorderRadius.circular(30),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        blurRadius: 6,
        offset: Offset(0, 3),
      ),
    ],
  ),
  child: ElevatedButton.icon(
    onPressed: () async {
      await saveImageToGallery(
        context,
        wallpaper.url,
        wallpaper.id,
      );
    },
    icon: const Icon(Icons.download_rounded, color: Colors.white),
    label: const Text(
      'Download',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    style: ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
    ),
  ),
),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
