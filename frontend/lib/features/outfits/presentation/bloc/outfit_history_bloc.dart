import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/outfit.dart';
import '../../domain/repositories/outfits_repository.dart';

abstract class OutfitHistoryEvent extends Equatable {
  const OutfitHistoryEvent();
  @override
  List<Object?> get props => [];
}

class OutfitHistoryFirstPageRequested extends OutfitHistoryEvent {
  const OutfitHistoryFirstPageRequested();
}

class OutfitHistoryNextPageRequested extends OutfitHistoryEvent {
  const OutfitHistoryNextPageRequested();
}

class OutfitHistoryRefreshed extends OutfitHistoryEvent {
  const OutfitHistoryRefreshed();
}

abstract class OutfitHistoryState extends Equatable {
  const OutfitHistoryState();
  @override
  List<Object?> get props => [];
}

class OutfitHistoryInitial extends OutfitHistoryState {}

class OutfitHistoryLoading extends OutfitHistoryState {}

class OutfitHistoryLoaded extends OutfitHistoryState {
  final List<Outfit> outfits;
  final int pageNumber;
  final bool hasNextPage;
  final bool isLoadingMore;

  const OutfitHistoryLoaded({
    required this.outfits,
    required this.pageNumber,
    required this.hasNextPage,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [outfits, pageNumber, hasNextPage, isLoadingMore];

  OutfitHistoryLoaded copyWith({
    List<Outfit>? outfits,
    int? pageNumber,
    bool? hasNextPage,
    bool? isLoadingMore,
  }) {
    return OutfitHistoryLoaded(
      outfits: outfits ?? this.outfits,
      pageNumber: pageNumber ?? this.pageNumber,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class OutfitHistoryError extends OutfitHistoryState {
  final String message;
  const OutfitHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class OutfitHistoryBloc extends Bloc<OutfitHistoryEvent, OutfitHistoryState> {
  final OutfitsRepository _repository;
  final int _pageSize;

  OutfitHistoryBloc(this._repository, {int pageSize = 20})
      : _pageSize = pageSize,
        super(OutfitHistoryInitial()) {
    on<OutfitHistoryFirstPageRequested>(_onFirstPage);
    on<OutfitHistoryNextPageRequested>(_onNextPage);
    on<OutfitHistoryRefreshed>(_onRefresh);
  }

  Future<void> _onFirstPage(
    OutfitHistoryFirstPageRequested event,
    Emitter<OutfitHistoryState> emit,
  ) async {
    emit(OutfitHistoryLoading());
    try {
      final page = await _repository.getHistory(pageNumber: 1, pageSize: _pageSize);
      emit(
        OutfitHistoryLoaded(
          outfits: page.items,
          pageNumber: page.pageNumber,
          hasNextPage: page.hasNextPage,
        ),
      );
    } catch (e) {
      emit(OutfitHistoryError(describeError(e)));
    }
  }

  Future<void> _onNextPage(
    OutfitHistoryNextPageRequested event,
    Emitter<OutfitHistoryState> emit,
  ) async {
    final current = state;
    if (current is! OutfitHistoryLoaded) return;
    if (!current.hasNextPage || current.isLoadingMore) return;

    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPageNumber = current.pageNumber + 1;
      final page = await _repository.getHistory(pageNumber: nextPageNumber, pageSize: _pageSize);
      emit(
        current.copyWith(
          outfits: [...current.outfits, ...page.items],
          pageNumber: page.pageNumber,
          hasNextPage: page.hasNextPage,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      // Keep the already loaded outfits when a "load more" call fails.
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onRefresh(
    OutfitHistoryRefreshed event,
    Emitter<OutfitHistoryState> emit,
  ) async {
    add(const OutfitHistoryFirstPageRequested());
  }
}

