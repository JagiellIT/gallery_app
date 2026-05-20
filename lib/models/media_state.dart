import 'media_item.dart';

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
