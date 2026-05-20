import 'package:flutter/material.dart';
import 'package:extended_image/extended_image.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/media_provider.dart';

class MediaGrid extends StatelessWidget {
  final List<MediaItem> media;
  const MediaGrid({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        return _MediaTile(item: item);
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  final MediaItem item;
  const _MediaTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // TODO: otworzyć podgląd
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Miniatura z photo_manager
          FutureBuilder<Widget>(
            future: _buildThumbnail(),
            builder: (context, snapshot) {
              if (snapshot.hasData) return snapshot.data!;
              return Container(color: Colors.grey[900]);
            },
          ),
          // Ikona wideo
          if (item.isVideo)
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<Widget> _buildThumbnail() async {
    final thumbData = await item.entity.thumbnailDataWithSize(
      ThumbnailSize(400, 400),
    );
    if (thumbData == null) {
      return Container(color: Colors.grey[900]);
    }
    return Image.memory(
      thumbData,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
    );
  }
}
