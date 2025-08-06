import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:wallapp/Controllers/WallpaperController.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wallapp/view/ImageView.dart';
import 'package:wallapp/webview.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WallpaperController controller = Get.put(WallpaperController());
    final TextEditingController searchController = TextEditingController();
    final ScrollController scrollController = ScrollController();
    final stt.SpeechToText speech = stt.SpeechToText(); // Initialize SpeechToText
    final RxBool isListening = false.obs; // Track listening state

    // Scroll listener for infinite scroll
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          !controller.isLoadingMore.value &&
          !controller.isLoading.value) {
        controller.fetchWallpapers(
          query: controller.currentQuery,
          loadMore: true,
        );
      }
    });

    // Initialize wallpapers
    controller.fetchWallpapers();

    // Voice search function
    void startListening() async {
      bool available = await speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (error) {
          isListening.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Speech recognition error: ${error.errorMsg}')),
          );
        },
      );

      if (available) {
        isListening.value = true;
        speech.listen(
          onResult: (result) {
            searchController.text = result.recognizedWords;
            if (result.finalResult) {
              controller.fetchWallpapers(query: searchController.text);
              isListening.value = false;
            }
          },
        );
      } else {
        isListening.value = false;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available')),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('NebulaPaper App'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search wallpapers (e.g., cars)...',
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Voice search button
                    Obx(() => IconButton(
                          icon: Icon(
                            isListening.value ? Icons.mic : Icons.mic_none,
                            color: isListening.value ? Colors.red : null,
                          ),
                          onPressed: startListening,
                        )),
                    // Text search button
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () {
                        controller.fetchWallpapers(query: searchController.text);
                      },
                    ),
                  ],
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                controller.fetchWallpapers(query: value);
              },
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.black),
              child: Center(
                child: Text(
                  'NebulaPaper',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacy Policy'),
              onTap: () {
                Get.to(
                  () => WebViewPage(
                    url:
                        'https://github.com/aspiredevshussaini1272/flutter-wallpaper-privacy/blob/main/README.md',
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share App'),
              onTap: () {
                Get.back();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Coming Soon'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Obx(
        () => controller.isLoading.value && controller.wallpapers.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : controller.error.value.isNotEmpty
                ? Center(child: Text(controller.error.value))
                : Column(
                    children: [
                      Expanded(
                        child: GridView.builder(
                          controller: scrollController,
                          scrollDirection: Axis.vertical,
                          padding: const EdgeInsets.all(8),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.7,
                          ),
                          itemCount: controller.wallpapers.length,
                          itemBuilder: (context, index) {
                            final wallpaper = controller.wallpapers[index];
                            return GestureDetector(
                              onTap: () {
                                Get.to(() => ImageView(wallpaper: wallpaper));
                              },
                              child: CachedNetworkImage(
                                imageUrl: wallpaper.url,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(Icons.error),
                              ),
                            );
                          },
                        ),
                      ),
                      if (controller.isLoadingMore.value)
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
      ),
    );
  }
}