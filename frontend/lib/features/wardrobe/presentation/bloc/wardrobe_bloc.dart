import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/clothing_item.dart';
import '../../domain/repositories/wardrobe_repository.dart';

// Events
abstract class WardrobeEvent extends Equatable {
  const WardrobeEvent();
  @override
  List<Object?> get props => [];
}

class WardrobeLoadRequested extends WardrobeEvent {
  final String? category;
  final String? season;
  final String? style;
  final String? color;
  final String? searchTerm;
  final bool? isFavorite;

  const WardrobeLoadRequested({
    this.category,
    this.season,
    this.style,
    this.color,
    this.searchTerm,
    this.isFavorite,
  });

  @override
  List<Object?> get props => [category, season, style, color, searchTerm, isFavorite];
}

class WardrobeLoadMoreRequested extends WardrobeEvent {
  const WardrobeLoadMoreRequested();
}

class WardrobeItemAdded extends WardrobeEvent {
  final ClothingItem item;
  final String? photoPath;
  final List<int>? photoBytes;
  final String? photoName;
  const WardrobeItemAdded(this.item, {this.photoPath, this.photoBytes, this.photoName});
  @override
  List<Object?> get props => [item, photoPath, photoBytes, photoName];
}

class WardrobeItemDeleted extends WardrobeEvent {
  final String itemId;
  const WardrobeItemDeleted(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class WardrobePhotoUploaded extends WardrobeEvent {
  final String itemId;
  final String? filePath;
  final List<int>? fileBytes;
  final String? fileName;
  const WardrobePhotoUploaded(this.itemId, {this.filePath, this.fileBytes, this.fileName});
  @override
  List<Object?> get props => [itemId, filePath, fileBytes, fileName];
}

// States
abstract class WardrobeState extends Equatable {
  const WardrobeState();
  @override
  List<Object?> get props => [];
}

class WardrobeInitial extends WardrobeState {}

class WardrobeLoading extends WardrobeState {}

class WardrobeLoaded extends WardrobeState {
  final List<ClothingItem> items;
  final String? activeCategory;
  final String? activeSeason;
  final String? activeSearchTerm;
  final int pageNumber;
  final int totalCount;
  final bool hasNextPage;
  final bool isLoadingMore;

  const WardrobeLoaded(
    this.items, {
    this.activeCategory,
    this.activeSeason,
    this.activeSearchTerm,
    this.pageNumber = 1,
    this.totalCount = 0,
    this.hasNextPage = false,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
        items,
        activeCategory,
        activeSeason,
        activeSearchTerm,
        pageNumber,
        totalCount,
        hasNextPage,
        isLoadingMore,
      ];

  WardrobeLoaded copyWith({
    List<ClothingItem>? items,
    String? activeCategory,
    String? activeSeason,
    String? activeSearchTerm,
    int? pageNumber,
    int? totalCount,
    bool? hasNextPage,
    bool? isLoadingMore,
  }) {
    return WardrobeLoaded(
      items ?? this.items,
      activeCategory: activeCategory ?? this.activeCategory,
      activeSeason: activeSeason ?? this.activeSeason,
      activeSearchTerm: activeSearchTerm ?? this.activeSearchTerm,
      pageNumber: pageNumber ?? this.pageNumber,
      totalCount: totalCount ?? this.totalCount,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class WardrobeError extends WardrobeState {
  final String message;
  const WardrobeError(this.message);
  @override
  List<Object?> get props => [message];
}

class WardrobeItemActionSuccess extends WardrobeState {
  final String message;
  const WardrobeItemActionSuccess(this.message);
}

// Bloc
class WardrobeBloc extends Bloc<WardrobeEvent, WardrobeState> {
  static const int _pageSize = 20;

  final WardrobeRepository _repository;

  WardrobeBloc(this._repository) : super(WardrobeInitial()) {
    on<WardrobeLoadRequested>(_onLoadRequested);
    on<WardrobeLoadMoreRequested>(_onLoadMoreRequested);
    on<WardrobeItemAdded>(_onItemAdded);
    on<WardrobeItemDeleted>(_onItemDeleted);
    on<WardrobePhotoUploaded>(_onPhotoUploaded);
  }

  Future<void> _onLoadRequested(WardrobeLoadRequested event, Emitter<WardrobeState> emit) async {
    emit(WardrobeLoading());
    try {
      final page = await _repository.getWardrobe(
        category: event.category,
        season: event.season,
        style: event.style,
        color: event.color,
        searchTerm: event.searchTerm,
        isFavorite: event.isFavorite,
        pageNumber: 1,
        pageSize: _pageSize,
      );
      emit(WardrobeLoaded(
        page.items,
        activeCategory: event.category,
        activeSeason: event.season,
        activeSearchTerm: event.searchTerm,
        pageNumber: page.pageNumber,
        totalCount: page.totalCount,
        hasNextPage: page.hasNextPage,
      ));
    } catch (e) {
      emit(WardrobeError(describeError(e)));
    }
  }

  Future<void> _onLoadMoreRequested(
    WardrobeLoadMoreRequested event,
    Emitter<WardrobeState> emit,
  ) async {
    final current = state;
    if (current is! WardrobeLoaded || !current.hasNextPage || current.isLoadingMore) return;

    emit(current.copyWith(isLoadingMore: true));
    try {
      final page = await _repository.getWardrobe(
        category: current.activeCategory,
        season: current.activeSeason,
        searchTerm: current.activeSearchTerm,
        pageNumber: current.pageNumber + 1,
        pageSize: _pageSize,
      );

      final existingIds = current.items.map((item) => item.id).toSet();
      final newItems = page.items.where((item) => !existingIds.contains(item.id)).toList();

      emit(current.copyWith(
        items: [...current.items, ...newItems],
        pageNumber: page.pageNumber,
        hasNextPage: page.hasNextPage,
        isLoadingMore: false,
      ));
    } catch (_) {
      // A failed "load more" must not throw away the items already on screen.
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onItemAdded(WardrobeItemAdded event, Emitter<WardrobeState> emit) async {
    try {
      emit(WardrobeLoading());
      final created = await _repository.addItem(event.item);
      var message = 'itemAdded';

      if (event.photoPath != null || event.photoBytes != null) {
        try {
          await _repository.uploadPhoto(
            created.id,
            filePath: event.photoPath,
            fileBytes: event.photoBytes,
            fileName: event.photoName,
          );
        } catch (_) {
          // The item itself was created; don't make the user add it again.
          message = 'itemAddedPhotoFailed';
        }
      }

      emit(WardrobeItemActionSuccess(message));
      add(const WardrobeLoadRequested());
    } catch (e) {
      emit(WardrobeError(describeError(e)));
    }
  }

  Future<void> _onItemDeleted(WardrobeItemDeleted event, Emitter<WardrobeState> emit) async {
    try {
      await _repository.deleteItem(event.itemId);
      emit(const WardrobeItemActionSuccess('itemDeleted'));
      add(const WardrobeLoadRequested());
    } catch (e) {
      emit(WardrobeError(describeError(e)));
    }
  }

  Future<void> _onPhotoUploaded(WardrobePhotoUploaded event, Emitter<WardrobeState> emit) async {
    try {
      await _repository.uploadPhoto(
        event.itemId,
        filePath: event.filePath,
        fileBytes: event.fileBytes,
        fileName: event.fileName,
      );
      emit(const WardrobeItemActionSuccess('photoUploaded'));
      add(const WardrobeLoadRequested());
    } catch (e) {
      emit(WardrobeError(describeError(e)));
    }
  }
}
