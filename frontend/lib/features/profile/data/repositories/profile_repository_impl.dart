import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  @override
  Future<Profile> getProfile() async {
    final data = await _remoteDataSource.getProfile();
    return Profile.fromJson(data);
  }

  @override
  Future<Profile> updateProfile(Map<String, dynamic> data) async {
    final result = await _remoteDataSource.updateProfile(data);
    return Profile.fromJson(result);
  }

  @override
  Future<StyleProfile> updateStyleProfile(Map<String, dynamic> data) async {
    final result = await _remoteDataSource.updateStyleProfile(data);
    return StyleProfile.fromJson(result);
  }
}
