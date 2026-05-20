import 'package:flutter/material.dart';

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
