import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../providers/media_provider.dart';
import 'context_menu.dart';

class MediaGrid extends StatelessWidget {
  final List<MediaItem> media;
  final List<MediaItem> allMedia;
  final void Function(MediaItem item, int index)? onTap;

  const MediaGrid({
    super.key,
    required this.media,
    required this.allMedia,
    this.onTap,
  });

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
        return _MediaTile(
          item: item,
          onTap: () => onTap?.call(item, index),
          onLongPress: (position) =>
              showMediaContextMenu(context, position, item),
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  final MediaItem item;
  final VoidCallback? onTap;
  final void Function(Offset position)? onLongPress;

  const _MediaTile({
    required this.item,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: (details) =>
          onLongPress?.call(details.globalPosition),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<Widget>(
            future: _buildThumbnail(),
            builder: (context, snapshot) {
              if (snapshot.hasData) return snapshot.data!;
              return Container(color: Colors.grey[900]);
            },
          ),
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
    try {
      final thumbData = await item.entity.thumbnailDataWithSize(
        const ThumbnailSize(400, 400),
      );
      if (thumbData != null && thumbData.isNotEmpty) {
        return Image.memory(
          thumbData,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
        );
      }
    } catch (_) {}
    return Container(color: Colors.grey[900]);
  }
}
