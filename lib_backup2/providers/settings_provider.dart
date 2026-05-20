import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ViewMode { grid, list, thumbnails }

class SettingsState {
  final ViewMode viewMode;
  final bool fastScroll;
  final DateTimeRange? dateRange;
  final ThemeMode themeMode;

  SettingsState({
    this.viewMode = ViewMode.grid,
    this.fastScroll = false,
    this.dateRange,
    this.themeMode = ThemeMode.system,
  });

  SettingsState copyWith({
    ViewMode? viewMode,
    bool? fastScroll,
    DateTimeRange? dateRange,
    ThemeMode? themeMode,
  }) {
    return SettingsState(
      viewMode: viewMode ?? this.viewMode,
      fastScroll: fastScroll ?? this.fastScroll,
      dateRange: dateRange,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(SettingsState());

  void setViewMode(ViewMode mode) => state = state.copyWith(viewMode: mode);

  void setFastScroll(bool enabled) => state = state.copyWith(fastScroll: enabled);

  void setDateRange(DateTimeRange? range) => state = state.copyWith(dateRange: range);

  void clearDateRange() => state = state.copyWith(dateRange: null);

  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
