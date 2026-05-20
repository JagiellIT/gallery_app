import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/media_provider.dart';
import 'context_menu.dart';

class MediaList extends StatelessWidget {
  final List<MediaItem> media;
  final List<MediaItem> allMedia;
  final void Function(MediaItem item, int index)? onTap;

  const MediaList({
    super.key,
    required this.media,
    required this.allMedia,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
        final sizeFormat = _formatSize(item.fileSize);
        return MediaListTile(
          item: item,
          dateFormat: dateFormat,
          sizeFormat: sizeFormat,
          onTap: () => onTap?.call(item, index),
          onLongPress: (position) =>
              showMediaContextMenu(context, position, item),
        );
      },
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class MediaListTile extends StatelessWidget {
  final MediaItem item;
  final DateFormat? dateFormat;
  final String? sizeFormat;
  final VoidCallback? onTap;
  final void Function(Offset position)? onLongPress;

  const MediaListTile({
    super.key,
    required this.item,
    this.dateFormat,
    this.sizeFormat,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final df = dateFormat ?? DateFormat('dd.MM.yyyy HH:mm');
    final sf = sizeFormat ?? '';
    return GestureDetector(
      onTap: onTap,
      onLongPressStart: (details) =>
          onLongPress?.call(details.globalPosition),
      child: ListTile(
        leading: SizedBox(
          width: 56,
          height: 56,
          child: FutureBuilder<Widget>(
            future: _buildThumb(item),
            builder: (_, snap) {
              if (snap.hasData) return snap.data!;
              return Container(color: Colors.grey[900]);
            },
          ),
        ),
        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${item.dateTime != null ? df.format(item.dateTime!) : "?"} • $sf',
        ),
        trailing: item.isVideo
            ? const Icon(Icons.videocam_rounded)
            : const Icon(Icons.image_rounded),
      ),
    );
  }

  Future<Widget> _buildThumb(MediaItem item) async {
    try {
      final data = await item.entity.thumbnailDataWithSize(
        ThumbnailSize(200, 200),
      );
      if (data != null && data.isNotEmpty) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.memory(data, fit: BoxFit.cover),
        );
      }
    } catch (_) {}
    return Container(color: Colors.grey[900]);
  }
}
