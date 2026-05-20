import 'package:photo_manager/photo_manager.dart';

class MediaItem {
  final AssetEntity entity;
  final String id;
  final String title;
  final DateTime? dateTime;
  final int fileSize;
  final String? relativePath;

  MediaItem({
    required this.entity,
    required this.id,
    required this.title,
    this.dateTime,
    required this.fileSize,
    this.relativePath,
  });

  bool get isVideo => entity.type == AssetType.video;
  bool get isImage => entity.type == AssetType.image;
}
