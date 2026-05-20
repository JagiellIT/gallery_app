import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import 'viewer.dart';
import 'favorites_db.dart';

class GalleryPage extends StatefulWidget {
  final String filter;

  const GalleryPage({super.key, required this.filter});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  List<AssetEntity> assets = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    await PhotoManager.requestPermissionExtend();

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.all,
    );

    final list = await albums.first.getAssetListPaged(
      page: 0,
      size: 500,
    );

    setState(() => assets = list);
  }

  bool match(AssetEntity e) {
    final q = widget.filter.toLowerCase();

    if (q.isEmpty) return true;

    if (q == "video") return e.type == AssetType.video;
    if (q == "photo") return e.type == AssetType.image;

    return e.id.toLowerCase().contains(q);
  }

  Future<Uint8List?> thumb(AssetEntity e) =>
      e.thumbnailDataWithSize(const ThumbnailSize(250, 250));

  @override
  Widget build(BuildContext context) {
    final filtered = assets.where(match).toList();

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: filtered.length,
      itemBuilder: (_, i) {
        final e = filtered[i];

        return FutureBuilder(
          future: thumb(e),
          builder: (_, snap) {
            if (!snap.hasData) return const SizedBox();

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Viewer(asset: e),
                  ),
                );
              },
              onLongPress: () => FavoritesDB.toggle(e.id),
              child: Image.memory(snap.data!, fit: BoxFit.cover),
            );
          },
        );
      },
    );
  }
}
