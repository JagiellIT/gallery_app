import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:photo_manager/photo_manager.dart';
import '../providers/media_provider.dart';

class MediaList extends StatelessWidget {
  final List<MediaItem> media;
  const MediaList({super.key, required this.media});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        final dateFormat = DateFormat('dd.MM.yyyy HH:mm');
        final sizeFormat = _formatSize(item.fileSize);

        return ListTile(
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
          title: Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${item.dateTime != null ? dateFormat.format(item.dateTime!) : "?"} • $sizeFormat',
          ),
          trailing: item.isVideo
              ? const Icon(Icons.videocam_rounded)
              : const Icon(Icons.image_rounded),
          onTap: () {
            // TODO: otworzyć podgląd
          },
        );
      },
    );
  }

  Future<Widget> _buildThumb(MediaItem item) async {
    final data = await item.entity.thumbnailDataWithSize(
      ThumbnailSize(200, 200),
    );
    if (data == null) return Container(color: Colors.grey[900]);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Image.memory(data, fit: BoxFit.cover),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
