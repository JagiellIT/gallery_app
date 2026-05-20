import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'settings_provider.dart';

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

class MediaState {
  final List<MediaItem> allMedia;
  final bool isLoading;
  final String? error;
  final DateTime? filterStartDate;
  final DateTime? filterEndDate;

  const MediaState({
    this.allMedia = const [],
    this.isLoading = false,
    this.error,
    this.filterStartDate,
    this.filterEndDate,
  });

  MediaState copyWith({
    List<MediaItem>? allMedia,
    bool? isLoading,
    String? error,
    DateTime? filterStartDate,
    DateTime? filterEndDate,
  }) {
    return MediaState(
      allMedia: allMedia ?? this.allMedia,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filterStartDate: filterStartDate ?? this.filterStartDate,
      filterEndDate: filterEndDate ?? this.filterEndDate,
    );
  }
}

class MediaNotifier extends Notifier<MediaState> {
  @override
  MediaState build() => const MediaState();

  Future<void> loadMedia() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await PhotoManager.requestPermissionExtend();
      if (!result.isAuth) {
        state = state.copyWith(
          isLoading: false,
          error: 'Brak uprawnień do odczytu mediów',
        );
        return;
      }

      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.common,
        hasAll: true,
      );

      final allAlbum = albums.firstWhere(
        (a) => a.isAll,
        orElse: () => albums.first,
      );

      final entities = await allAlbum.getAssetListPaged(
        page: 0,
        size: 100000,
      );

      final mediaItems = <MediaItem>[];
      for (final e in entities) {
        int fileSize = 0;
        try {
          final file = await e.file;
          if (file != null) {
            fileSize = await file.length();
          }
        } catch (_) {
          fileSize = 0;
        }

        mediaItems.add(MediaItem(
          entity: e,
          id: e.id,
          title: e.title ?? 'Bez nazwy',
          dateTime: e.createDateTime,
          fileSize: fileSize,
          relativePath: e.relativePath,
        ));
      }

      state = MediaState(allMedia: mediaItems, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Błąd ładowania: $e',
      );
    }
  }

  Future<void> refresh() async {
    await loadMedia();
  }

  void setDateFilter({DateTime? startDate, DateTime? endDate}) {
    state = state.copyWith(
      filterStartDate: startDate,
      filterEndDate: endDate,
    );
  }

  void clearDateFilter() {
    state = state.copyWith(
      filterStartDate: null,
      filterEndDate: null,
    );
  }

  List<MediaItem> getFilteredMedia(SettingsState settings) {
    var items = List<MediaItem>.from(state.allMedia);

    if (!settings.showImages) {
      items = items.where((m) => m.isVideo).toList();
    }
    if (!settings.showVideos) {
      items = items.where((m) => m.isImage).toList();
    }

    if (state.filterStartDate != null) {
      items = items.where((m) {
        final dt = m.dateTime;
        if (dt == null) return false;
        return dt.isAfter(state.filterStartDate!) ||
            dt.isAtSameMomentAs(state.filterStartDate!);
      }).toList();
    }
    if (state.filterEndDate != null) {
      items = items.where((m) {
        final dt = m.dateTime;
        if (dt == null) return false;
        return dt.isBefore(state.filterEndDate!) ||
            dt.isAtSameMomentAs(state.filterEndDate!);
      }).toList();
    }

    switch (settings.sortMode) {
      case SortMode.newestFirst:
        items.sort((a, b) => (b.dateTime ?? DateTime(2000))
            .compareTo(a.dateTime ?? DateTime(2000)));
        break;
      case SortMode.oldestFirst:
        items.sort((a, b) => (a.dateTime ?? DateTime(2000))
            .compareTo(b.dateTime ?? DateTime(2000)));
        break;
      case SortMode.sizeDesc:
        items.sort((a, b) => b.fileSize.compareTo(a.fileSize));
        break;
      case SortMode.sizeAsc:
        items.sort((a, b) => a.fileSize.compareTo(b.fileSize));
        break;
      case SortMode.camera:
        items = items
            .where((m) =>
                m.relativePath?.toLowerCase().contains('dcim') ?? false)
            .toList();
        items.sort((a, b) => (b.dateTime ?? DateTime(2000))
            .compareTo(a.dateTime ?? DateTime(2000)));
        break;
      case SortMode.screenshots:
        items = items
            .where((m) =>
                m.relativePath?.toLowerCase().contains('screenshot') ??
                false)
            .toList();
        items.sort((a, b) => (b.dateTime ?? DateTime(2000))
            .compareTo(a.dateTime ?? DateTime(2000)));
        break;
    }

    return items;
  }
}

final mediaProvider = NotifierProvider<MediaNotifier, MediaState>(
  MediaNotifier.new,
);

final filteredMediaProvider = Provider<List<MediaItem>>((ref) {
  final media = ref.watch(mediaProvider);
  final settings = ref.watch(settingsProvider);
  return ref.read(mediaProvider.notifier).getFilteredMedia(settings);
});
