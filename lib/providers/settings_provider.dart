import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ViewMode { grid, list, thumbnails }

enum SortMode {
  newestFirst,
  oldestFirst,
  sizeDesc,
  sizeAsc,
  camera,
  screenshots,
}

class SettingsState {
  final ThemeMode themeMode;
  final ViewMode viewMode;
  final SortMode sortMode;
  final bool showVideos;
  final bool showImages;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.viewMode = ViewMode.grid,
    this.sortMode = SortMode.newestFirst,
    this.showVideos = true,
    this.showImages = true,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    ViewMode? viewMode,
    SortMode? sortMode,
    bool? showVideos,
    bool? showImages,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      viewMode: viewMode ?? this.viewMode,
      sortMode: sortMode ?? this.sortMode,
      showVideos: showVideos ?? this.showVideos,
      showImages: showImages ?? this.showImages,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() => const SettingsState();

  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);
  void setViewMode(ViewMode mode) => state = state.copyWith(viewMode: mode);
  void setSortMode(SortMode mode) => state = state.copyWith(sortMode: mode);
  void toggleVideos() => state = state.copyWith(showVideos: !state.showVideos);
  void toggleImages() => state = state.copyWith(showImages: !state.showImages);
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);
