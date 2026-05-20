import 'package:flutter/material.dart';
import '../providers/media_provider.dart';
import 'package:photo_manager/photo_manager.dart';

class MediaThumbnails extends StatelessWidget {
  final List<MediaItem> media;
  const MediaThumbnails({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            height: 120,
            child: GestureDetector(
              onTap: () {
                // TODO: otworzyć podgląd
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FutureBuilder<Widget>(
                      future: _buildThumb(item),
                      builder: (_, snap) {
                        if (snap.hasData) return snap.data!;
                        return Container(color: Colors.grey[900]);
                      },
                    ),
                    if (item.isVideo)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<Widget> _buildThumb(MediaItem item) async {
    final data = await item.entity.thumbnailDataWithSize(
      ThumbnailSize(800, 400),
    );
    if (data == null) return Container(color: Colors.grey[900]);
    return Image.memory(data, fit: BoxFit.cover);
  }
}
