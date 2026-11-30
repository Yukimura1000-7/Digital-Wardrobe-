import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {}

class ProfileUpdateRequested extends ProfileEvent {
  final Map<String, dynamic> data;
  const ProfileUpdateRequested(this.data);
}

class StyleProfileUpdateRequested extends ProfileEvent {
  final Map<String, dynamic> data;
  const StyleProfileUpdateRequested(this.data);
}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileSaving extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Profile profile;
  const ProfileLoaded(this.profile);
  @override
  List<Object?> get props => [profile];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
}

class ProfileUpdateSuccess extends ProfileState {}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _repository;

  ProfileBloc(this._repository) : super(ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileUpdateRequested>(_onUpdate);
    on<StyleProfileUpdateRequested>(_onStyleUpdate);
  }

  Future<void> _onLoad(ProfileLoadRequested event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final profile = await _repository.getProfile();
      emit(ProfileLoaded(profile));
    } catch (e) {
      emit(ProfileError(describeError(e)));
    }
  }

  Future<void> _onUpdate(ProfileUpdateRequested event, Emitter<ProfileState> emit) async {
    emit(ProfileSaving());
    try {
      await _repository.updateProfile(event.data);
      emit(ProfileUpdateSuccess());
    } catch (e) {
      emit(ProfileError(describeError(e)));
    }
  }

  Future<void> _onStyleUpdate(StyleProfileUpdateRequested event, Emitter<ProfileState> emit) async {
    emit(ProfileSaving());
    try {
      await _repository.updateStyleProfile(event.data);
      emit(ProfileUpdateSuccess());
    } catch (e) {
      emit(ProfileError(describeError(e)));
    }
  }
}
