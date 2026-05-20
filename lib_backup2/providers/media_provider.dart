import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'settings_provider.dart';

class MediaItem {
  final AssetEntity entity;
  String get title => entity.title ?? '';
  bool get isVideo => entity.type == AssetType.video;

  MediaItem(this.entity);
}

class MediaState {
  final bool isLoading;
  final String? error;
  final List<MediaItem> items;

  MediaState({this.isLoading = false, this.error, this.items = const []});

  MediaState copyWith({bool? isLoading, String? error, List<MediaItem>? items}) {
    return MediaState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      items: items ?? this.items,
    );
  }
}

class MediaNotifier extends StateNotifier<MediaState> {
  MediaNotifier() : super(MediaState());

  Future<void> loadMedia() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final permitted = await PhotoManager.requestPermissionExtend();
      if (!permitted.isAuth) {
        state = state.copyWith(isLoading: false, error: 'Brak uprawnień do mediów');
        return;
      }

      final albums = await PhotoManager.getAssetPathList(onlyAll: true, type: RequestType.common);
      if (albums.isEmpty) {
        state = state.copyWith(isLoading: false, items: []);
        return;
      }

      final all = albums.first;
      final assets = await all.getAssetListPaged(page: 0, size: 10000);
      final items = assets.map((a) => MediaItem(a)).toList();
      state = state.copyWith(isLoading: false, items: items);
    } catch (e, st) {
      debugPrint('loadMedia error: $e\n$st');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async => loadMedia();
}

final mediaProvider = StateNotifierProvider<MediaNotifier, MediaState>(
  (ref) => MediaNotifier(),
);

final filteredMediaProvider = Provider<List<MediaItem>>((ref) {
  final mediaState = ref.watch(mediaProvider);
  final settings = ref.watch(settingsProvider);

  final items = mediaState.items;
  final range = settings.dateRange;
  if (range == null) return items;

  final start = DateTime(range.start.year, range.start.month, range.start.day);
  final end = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);

  return items.where((m) {
    final dt = m.entity.createDateTime;
    return dt.isAfter(start.subtract(const Duration(seconds: 1))) && dt.isBefore(end.add(const Duration(seconds: 1)));
  }).toList();
});
