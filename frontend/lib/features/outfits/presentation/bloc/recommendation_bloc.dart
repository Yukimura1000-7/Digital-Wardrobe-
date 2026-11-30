import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/outfit.dart';
import '../../domain/repositories/outfits_repository.dart';

// Events
abstract class RecommendationEvent extends Equatable {
  const RecommendationEvent();
  @override
  List<Object?> get props => [];
}

class RecommendationRequested extends RecommendationEvent {
  final String? mood;
  final String? city;

  const RecommendationRequested({this.mood, this.city});

  @override
  List<Object?> get props => [mood, city];
}

class OutfitLiked extends RecommendationEvent {
  final String outfitId;
  const OutfitLiked(this.outfitId);
}

class OutfitDisliked extends RecommendationEvent {
  final String outfitId;
  const OutfitDisliked(this.outfitId);
}

// States
abstract class RecommendationState extends Equatable {
  const RecommendationState();
  @override
  List<Object?> get props => [];
}

class RecommendationInitial extends RecommendationState {}

class RecommendationLoading extends RecommendationState {}

class RecommendationLoaded extends RecommendationState {
  final List<Outfit> outfits;
  final int currentIndex;
  final String? mood;

  const RecommendationLoaded(this.outfits, {this.currentIndex = 0, this.mood});

  @override
  List<Object?> get props => [outfits, currentIndex, mood];
}

class RecommendationEmpty extends RecommendationState {}

class RecommendationError extends RecommendationState {
  final String message;
  const RecommendationError(this.message);
  @override
  List<Object?> get props => [message];
}

// Bloc
class RecommendationBloc extends Bloc<RecommendationEvent, RecommendationState> {
  final OutfitsRepository _repository;

  RecommendationBloc(this._repository) : super(RecommendationInitial()) {
    on<RecommendationRequested>(_onRequested);
    on<OutfitLiked>(_onLiked);
    on<OutfitDisliked>(_onDisliked);
  }

  Future<void> _onRequested(RecommendationRequested event, Emitter<RecommendationState> emit) async {
    emit(RecommendationLoading());
    try {
      final outfits = await _repository.getRecommendations(
        mood: event.mood,
        city: event.city,
      );
      if (outfits.isEmpty) {
        emit(RecommendationEmpty());
      } else {
        emit(RecommendationLoaded(outfits, mood: event.mood));
      }
    } catch (e) {
      emit(RecommendationError(describeError(e)));
    }
  }

  Future<void> _onLiked(OutfitLiked event, Emitter<RecommendationState> emit) async {
    final current = state;
    try {
      await _repository.likeOutfit(event.outfitId);
    } catch (e) {
      emit(RecommendationError(describeError(e)));
      return;
    }
    if (current is RecommendationLoaded) {
      _emitNext(current, emit);
    }
  }

  Future<void> _onDisliked(OutfitDisliked event, Emitter<RecommendationState> emit) async {
    final current = state;
    try {
      await _repository.dislikeOutfit(event.outfitId);
    } catch (e) {
      emit(RecommendationError(describeError(e)));
      return;
    }
    if (current is RecommendationLoaded) {
      _emitNext(current, emit);
    }
  }

  void _emitNext(RecommendationLoaded current, Emitter<RecommendationState> emit) {
    final nextIndex = current.currentIndex + 1;
    if (nextIndex >= current.outfits.length) {
      emit(RecommendationEmpty());
    } else {
      emit(RecommendationLoaded(
        current.outfits,
        currentIndex: nextIndex,
        mood: current.mood,
      ));
    }
  }
}
