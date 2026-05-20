import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/media_provider.dart';
import 'context_menu.dart';

class MediaThumbnails extends StatelessWidget {
  final List<MediaItem> media;
  final List<MediaItem> allMedia;
  final void Function(MediaItem item, int index)? onTap;

  const MediaThumbnails({
    super.key,
    required this.media,
    required this.allMedia,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        return _ThumbnailTile(
          item: item,
          onTap: () => onTap?.call(item, index),
          onLongPress: (position) =>
              showMediaContextMenu(context, position, item),
        );
      },
    );
  }
}

class _ThumbnailTile extends StatelessWidget {
  final MediaItem item;
  final VoidCallback? onTap;
  final void Function(Offset position)? onLongPress;

  const _ThumbnailTile({
    required this.item,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 120,
        child: GestureDetector(
          onTap: onTap,
          onLongPressStart: (details) =>
              onLongPress?.call(details.globalPosition),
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
  }

  Future<Widget> _buildThumb(MediaItem item) async {
    try {
      final data = await item.entity.thumbnailDataWithSize(
        ThumbnailSize(800, 400),
      );
      if (data != null && data.isNotEmpty) {
        return Image.memory(data, fit: BoxFit.cover);
      }
    } catch (_) {}
    return Container(color: Colors.grey[900]);
  }
}
