import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

import '../providers/media_provider.dart';
import '../providers/settings_provider.dart';
import 'browser_screen.dart';
import 'settings_sheet.dart';
import 'fullscreen_photo_page.dart';
import '../utils/platform_helpers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final mediaState = ref.watch(mediaProvider);
    final settings = ref.watch(settingsProvider);
    final filteredMedia = ref.watch(filteredMediaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeria'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(mediaProvider.notifier).refresh(),
            tooltip: 'Odśwież',
          ),
          IconButton(
            icon: const Icon(Icons.folder_open_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BrowserScreen()),
              );
            },
            tooltip: 'Przeglądaj',
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _showSettingsSheet(context),
            tooltip: 'Ustawienia',
          ),
        ],
      ),
      body: _buildBody(mediaState, filteredMedia, settings),
    );
  }

  Widget _buildBody(
    MediaState mediaState,
    List<MediaItem> media,
    SettingsState settings,
  ) {
    if (mediaState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (mediaState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(mediaState.error!,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => ref.read(mediaProvider.notifier).loadMedia(),
              icon: const Icon(Icons.refresh),
              label: const Text('Spróbuj ponownie'),
            ),
          ],
        ),
      );
    }

    if (media.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text('Brak mediów',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Zrób zdjęcie lub dodaj pliki',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    )),
          ],
        ),
      );
    }

    switch (settings.viewMode) {
      case ViewMode.grid:
        return _buildGroupedGrid(media);
      case ViewMode.list:
        return _buildListView(media);
      case ViewMode.thumbnails:
        return _buildThumbnailsView(media);
    }
  }

  // Grupowanie po dniach
  Map<String, List<MediaItem>> _groupByDay(List<MediaItem> media) {
    final map = <String, List<MediaItem>>{};
    final df = DateFormat.yMMMMd();
    for (final item in media) {
      final dt = item.entity.createDateTime;
      final key = df.format(dt);
      map.putIfAbsent(key, () => []).add(item);
    }
    // sort descending by date
    final entries = map.entries.toList()
      ..sort((a, b) {
        final da = DateFormat.yMMMMd().parse(a.key);
        final db = DateFormat.yMMMMd().parse(b.key);
        return db.compareTo(da);
      });
    return Map.fromEntries(entries);
  }

  Widget _buildGroupedGrid(List<MediaItem> media) {
    final grouped = _groupByDay(media);
    return ListView(
      padding: const EdgeInsets.all(8),
      children: grouped.entries.map((entry) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(entry.key, style: Theme.of(context).textTheme.titleMedium),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: entry.value.length,
              itemBuilder: (context, index) {
                final item = entry.value[index];
                final entity = item.entity;
                final heroTag = entity.id;
                return GestureDetector(
                  onTap: () => _openFullscreenEntities(entry.value.map((e) => e.entity).toList(), index),
                  onLongPress: () => _showItemOptions(context, item),
                  child: Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: _buildThumbnailFromEntity(entity),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildGridView(List<MediaItem> media) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: media.length,
      itemBuilder: (context, index) {
        final item = media[index];
        final entity = item.entity;
        final heroTag = entity.id;

        return GestureDetector(
          onTap: () => _openFullscreenEntities(media.map((m) => m.entity).toList(), index),
          onLongPress: () => _showItemOptions(context, item),
          child: Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: _buildThumbnailFromEntity(entity),
            ),
          ),
        );
      },
    );
  }

  Widget _buildListView(List<MediaItem> media) {
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: media.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = media[index];
        final entity = item.entity;
        final heroTag = entity.id;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          leading: Hero(tag: heroTag, child: SizedBox(width: 72, height: 72, child: _buildThumbnailFromEntity(entity, width: 72, height: 72))),
          title: Text(item.title),
          subtitle: Text(item.isVideo ? 'Wideo' : 'Obraz'),
          onTap: () => _openFullscreenEntities(media.map((m) => m.entity).toList(), index),
          onLongPress: () => _showItemOptions(context, item),
        );
      },
    );
  }

  Widget _buildThumbnailsView(List<MediaItem> media) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: List.generate(media.length, (index) {
            final item = media[index];
            final entity = item.entity;
            final heroTag = entity.id;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: GestureDetector(
                onTap: () => _openFullscreenEntities(media.map((m) => m.entity).toList(), index),
                onLongPress: () => _showItemOptions(context, item),
                child: Hero(
                  tag: heroTag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(width: 140, height: 90, child: _buildThumbnailFromEntity(entity, width: 140, height: 90)),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildThumbnailFromEntity(AssetEntity entity, {double? width, double? height}) {
    final provider = AssetEntityImageProvider(entity, isOriginal: false);
    return Image(image: provider, fit: BoxFit.cover, width: width, height: height);
  }

  Future<void> _openFullscreenEntities(List<AssetEntity> entities, int initialIndex) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FullscreenPhotoPage(mediaEntities: entities, initialIndex: initialIndex),
      ),
    );

    if (result == true) {
      await ref.read(mediaProvider.notifier).loadMedia();
    }
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  void _showItemOptions(BuildContext context, MediaItem item) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('Otwórz'),
                onTap: () {
                  Navigator.pop(context);
                  _openFullscreenEntities([item.entity], 0);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Udostępnij'),
                onTap: () async {
                  Navigator.pop(context);
                  final file = await item.entity.file;
                  if (file != null) {
                    final xfile = XFile(file.path);
                    await Share.shareXFiles([xfile]);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie można uzyskać pliku do udostępnienia')));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Usuń'),
                onTap: () async {
                  Navigator.pop(context);
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Usuń'),
                      content: const Text('Czy na pewno chcesz usunąć ten plik?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Anuluj')),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Usuń')),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    try {
                      await PhotoManager.editor.deleteWithIds([item.entity.id]);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usunięto')));
                      await ref.read(mediaProvider.notifier).loadMedia();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Błąd usuwania: $e')));
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
