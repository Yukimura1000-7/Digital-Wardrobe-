import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../bloc/profile_bloc.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;

    return BlocProvider(
      create: (_) => getIt<ProfileBloc>()..add(ProfileLoadRequested()),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(AppStrings.get('editProfile', locale)),
        ),
        body: SafeArea(
          top: false,
          child: PageFrame(
            maxWidth: 760,
            child: BlocConsumer<ProfileBloc, ProfileState>(
              listener: (context, state) {
                if (state is ProfileLoaded) {
                  if (_firstNameController.text.isEmpty) {
                    _firstNameController.text = state.profile.firstName;
                    _lastNameController.text = state.profile.lastName;
                    _cityController.text = state.profile.city ?? '';
                  }
                } else if (state is ProfileUpdateSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.get('profileSaved', locale))),
                  );
                  if (context.canPop()) context.pop();
                } else if (state is ProfileError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 40),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StaggeredFadeIn(
                          child: AtelierCard(
                            padding: const EdgeInsets.all(24),
                            child: Row(
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: palette.heroGradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Text('🪞', style: TextStyle(fontSize: 28)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.get('makeItYours', locale),
                                        style: Theme.of(context).textTheme.headlineSmall,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        AppStrings.get('makeItYoursHint', locale),
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: palette.muted,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        AtelierCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _firstNameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('firstName', locale),
                                  prefixIcon: const Icon(Icons.person_outline_rounded),
                                ),
                                validator: (v) => (v?.trim().isNotEmpty == true)
                                    ? null
                                    : AppStrings.get('required', locale),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _lastNameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('lastName', locale),
                                  prefixIcon: const Icon(Icons.badge_outlined),
                                ),
                                validator: (v) => (v?.trim().isNotEmpty == true)
                                    ? null
                                    : AppStrings.get('required', locale),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _cityController,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('city', locale),
                                  prefixIcon: const Icon(Icons.location_city_outlined),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                AppStrings.get('cityWeatherHint', locale),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: palette.muted,
                                    ),
                              ),
                              const SizedBox(height: 24),
                              BrandButton(
                                label: state is ProfileSaving
                                    ? AppStrings.get('saving', locale)
                                    : AppStrings.get('save', locale),
                                icon: Icons.check_rounded,
                                loading: state is ProfileSaving,
                                onPressed: state is ProfileSaving
                                    ? null
                                    : () {
                                        if (_formKey.currentState!.validate()) {
                                          context.read<ProfileBloc>().add(
                                                ProfileUpdateRequested({
                                                  'firstName': _firstNameController.text.trim(),
                                                  'lastName': _lastNameController.text.trim(),
                                                  'city': _cityController.text.trim(),
                                                }),
                                              );
                                        }
                                      },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
