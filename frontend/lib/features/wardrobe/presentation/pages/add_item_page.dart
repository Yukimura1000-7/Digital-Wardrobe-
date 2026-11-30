import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../../domain/entities/clothing_item.dart';
import '../../domain/entities/clothing_photo_analysis.dart';
import '../../domain/repositories/wardrobe_repository.dart';
import '../bloc/wardrobe_bloc.dart';

class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();

  String _category = 'Top';
  String _season = 'AllYear';
  String _style = 'Casual';
  String _color = 'Black';
  String _pattern = 'Solid';
  String _material = 'Cotton';
  XFile? _photoFile;
  Uint8List? _photoBytes;
  bool _analyzing = false;
  int _analysisToken = 0;
  String? _analysisError;
  ClothingPhotoAnalysis? _analysis;

  static const _categories = [
    ('Top', 'catTop', '👕'),
    ('Bottom', 'catBottom', '👖'),
    ('Shoes', 'catShoes', '👟'),
    ('Outerwear', 'catOuterwear', '🧥'),
    ('Accessories', 'catAccessory', '👜'),
    ('Dress', 'catDress', '👗'),
    ('Sportswear', 'catSportswear', '🎽'),
    ('Underwear', 'catUnderwear', '🩲'),
  ];

  static const _seasons = [
    ('Spring', 'seaSpring', '🌱'),
    ('Summer', 'seaSummer', '☀️'),
    ('Autumn', 'seaAutumn', '🍂'),
    ('Winter', 'seaWinter', '❄️'),
    ('AllYear', 'seaAllSeason', '🌍'),
  ];

  static const _styles = [
    ('Casual', 'stylCasual'),
    ('Formal', 'stylFormal'),
    ('Business', 'stylBusiness'),
    ('Sporty', 'stylSporty'),
    ('Streetwear', 'stylStreetwear'),
    ('Bohemian', 'stylBohemian'),
    ('Classic', 'stylClassic'),
    ('Minimalist', 'stylMinimalist'),
    ('Romantic', 'stylRomantic'),
    ('Grunge', 'stylGrunge'),
  ];

  static const _colors = [
    ('Black', 'colBlack'),
    ('White', 'colWhite'),
    ('Gray', 'colGray'),
    ('Navy', 'colNavy'),
    ('Blue', 'colBlue'),
    ('LightBlue', 'colLightBlue'),
    ('Red', 'colRed'),
    ('Burgundy', 'colBurgundy'),
    ('Pink', 'colPink'),
    ('Orange', 'colOrange'),
    ('Yellow', 'colYellow'),
    ('Green', 'colGreen'),
    ('Olive', 'colOlive'),
    ('Brown', 'colBrown'),
    ('Beige', 'colBeige'),
    ('Purple', 'colPurple'),
    ('Teal', 'colTeal'),
    ('Coral', 'colCoral'),
    ('Gold', 'colGold'),
    ('Silver', 'colSilver'),
    ('Multicolor', 'colMulticolor'),
  ];

  static const _patterns = [
    ('Solid', 'patSolid'),
    ('Striped', 'patStriped'),
    ('Plaid', 'patPlaid'),
    ('Floral', 'patFloral'),
    ('Polka', 'patPolka'),
    ('Geometric', 'patGeometric'),
    ('Camo', 'patCamo'),
    ('Animal', 'patAnimal'),
    ('Abstract', 'patAbstract'),
    ('Graphic', 'patGraphic'),
  ];

  static const _materials = [
    ('Cotton', 'matCotton'),
    ('Polyester', 'matPolyester'),
    ('Wool', 'matWool'),
    ('Silk', 'matSilk'),
    ('Linen', 'matLinen'),
    ('Denim', 'matDenim'),
    ('Leather', 'matLeather'),
    ('Suede', 'matSuede'),
    ('Nylon', 'matNylon'),
    ('Cashmere', 'matCashmere'),
    ('Fleece', 'matFleece'),
    ('Velvet', 'matVelvet'),
    ('Synthetic', 'matSynthetic'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    return BlocProvider(
      create: (_) => getIt<WardrobeBloc>(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(AppStrings.get('addItem', locale)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: BrandButton(
                label: AppStrings.get('save', locale),
                icon: Icons.check_rounded,
                small: true,
                expanded: false,
                onPressed: () => _submit(context),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: BlocConsumer<WardrobeBloc, WardrobeState>(
            listener: (context, state) {
              if (state is WardrobeItemActionSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.get(state.message, locale))),
                );
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/wardrobe');
                }
              } else if (state is WardrobeError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              final loading = state is WardrobeLoading;
              return PageFrame(
                maxWidth: 980,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 48),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StaggeredFadeIn(
                          child: _PhotoSection(
                            locale: locale,
                            imageBytes: _photoBytes,
                            analyzing: _analyzing,
                            onPick: _pickPhoto,
                            onRemove: () => setState(() {
                              _analysisToken++;
                              _photoFile = null;
                              _photoBytes = null;
                              _analysis = null;
                              _analysisError = null;
                              _analyzing = false;
                            }),
                          ),
                        ),
                        if (_analyzing || _analysis != null || _analysisError != null) ...[
                          const SizedBox(height: 12),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 320),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _analyzing
                                ? _AiStatusCard(
                                    key: const ValueKey('analyzing'),
                                    icon: '✨',
                                    title: AppStrings.get('analyzingPhoto', locale),
                                    subtitle: AppStrings.get('aiFillManually', locale),
                                  )
                                : _analysis != null
                                    ? _AnalysisCard(
                                        key: const ValueKey('analysis'),
                                        analysis: _analysis!,
                                        locale: locale,
                                      )
                                    : _AiStatusCard(
                                        key: const ValueKey('error'),
                                        icon: '🤖',
                                        title: AppStrings.get('aiNotFound', locale),
                                        subtitle: _analysisError,
                                      ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        AtelierCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                title: AppStrings.get('pieceDetails', locale),
                                subtitle: AppStrings.get('pieceDetailsHint', locale),
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('name', locale),
                                  prefixIcon: const Icon(Icons.sell_outlined),
                                ),
                                validator: (v) => (v?.trim().isNotEmpty == true)
                                    ? null
                                    : AppStrings.get('required', locale),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _brandController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('brandOptional', locale),
                                  prefixIcon: const Icon(Icons.local_offer_outlined),
                                ),
                              ),
                              const SizedBox(height: 22),
                              _Label(AppStrings.get('category', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 9,
                                runSpacing: 9,
                                children: [
                                  for (final (value, key, emoji) in _categories)
                                    AppPill(
                                      label: AppStrings.get(key, locale),
                                      emoji: emoji,
                                      selected: _category == value,
                                      onTap: () => setState(() => _category = value),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AtelierCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                title: AppStrings.get('whereItFits', locale),
                                subtitle: AppStrings.get('whereItFitsHint', locale),
                              ),
                              const SizedBox(height: 20),
                              _Label(AppStrings.get('season', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 9,
                                runSpacing: 9,
                                children: [
                                  for (final (value, key, emoji) in _seasons)
                                    AppPill(
                                      label: AppStrings.get(key, locale),
                                      emoji: emoji,
                                      selected: _season == value,
                                      onTap: () => setState(() => _season = value),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _Label(AppStrings.get('style', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 9,
                                runSpacing: 9,
                                children: [
                                  for (final (value, key) in _styles)
                                    AppPill(
                                      label: AppStrings.get(key, locale),
                                      selected: _style == value,
                                      onTap: () => setState(() => _style = value),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AtelierCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                title: AppStrings.get('colorsAndTexture', locale),
                                subtitle: AppStrings.get('colorsAndTextureHint', locale),
                              ),
                              const SizedBox(height: 18),
                              _Label(AppStrings.get('color', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final (value, key) in _colors)
                                    _ColorChoice(
                                      label: AppStrings.get(key, locale),
                                      colorName: value,
                                      selected: _color == value,
                                      onTap: () => setState(() => _color = value),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _Label(AppStrings.get('pattern', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 9,
                                runSpacing: 9,
                                children: [
                                  for (final (value, key) in _patterns)
                                    AppPill(
                                      label: AppStrings.get(key, locale),
                                      selected: _pattern == value,
                                      onTap: () => setState(() => _pattern = value),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _Label(AppStrings.get('material', locale)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 9,
                                runSpacing: 9,
                                children: [
                                  for (final (value, key) in _materials)
                                    AppPill(
                                      label: AppStrings.get(key, locale),
                                      selected: _material == value,
                                      onTap: () => setState(() => _material = value),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AtelierCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                title: AppStrings.get('finishingTouches', locale),
                                subtitle: AppStrings.get('finishingTouchesHint', locale),
                              ),
                              const SizedBox(height: 18),
                              TextFormField(
                                controller: _tagsController,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('tagsOptional', locale),
                                  prefixIcon: const Icon(Icons.tag_rounded),
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _notesController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: AppStrings.get('notesOptional', locale),
                                  prefixIcon: const Icon(Icons.notes_rounded),
                                  alignLabelWithHint: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        BrandButton(
                          label: loading
                              ? AppStrings.get('saving', locale)
                              : AppStrings.get('addToWardrobe', locale),
                          icon: Icons.check_rounded,
                          loading: loading,
                          onPressed: loading ? null : () => _submit(context),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: () => context.pop(),
                          child: Text(AppStrings.get('cancel', locale)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1400, imageQuality: 88);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photoFile = image;
      _photoBytes = bytes;
      _analysis = null;
      _analysisError = null;
    });
    final token = ++_analysisToken;
    await _analyzePhoto(bytes, image.name, context.read<LocaleCubit>().state, token);
  }

  Future<void> _analyzePhoto(
    Uint8List bytes,
    String fileName,
    String locale,
    int token,
  ) async {
    setState(() {
      _analyzing = true;
      _analysisError = null;
    });

    try {
      final analysis = await getIt<WardrobeRepository>().analyzePhoto(
        bytes: bytes,
        fileName: fileName,
      );
      if (!mounted || token != _analysisToken) return;

      if (analysis == null) {
        setState(() {
          _analyzing = false;
          _analysisError = AppStrings.get('aiNotFound', locale);
        });
        return;
      }

      setState(() {
        _analyzing = false;
        _analysis = analysis;
        _category = analysis.category ?? _category;
        _color = analysis.color ?? _color;
        _style = analysis.style ?? _style;
        _pattern = analysis.pattern ?? _pattern;
        _material = analysis.material ?? _material;
        _season = analysis.season ?? _season;

        final typeLabel = itemTypeLabel(analysis.itemType, locale);
        if (_nameController.text.trim().isEmpty && typeLabel.isNotEmpty) {
          _nameController.text = typeLabel;
        }
        if (_tagsController.text.trim().isEmpty && analysis.tags.isNotEmpty) {
          _tagsController.text = analysis.tags.take(5).join(', ');
        }
      });
    } catch (e) {
      if (!mounted || token != _analysisToken) return;
      setState(() {
        _analyzing = false;
        _analysisError = describeError(e);
      });
    }
  }

  Future<void> _submit(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;
    final item = ClothingItem(
      id: '',
      name: _nameController.text.trim(),
      brand: _brandController.text.trim().isEmpty ? null : _brandController.text.trim(),
      category: _category,
      season: _season,
      style: _style,
      color: _color,
      pattern: _pattern,
      material: _material,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      tags: _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toSet()
          .toList(),
      createdAt: DateTime.now(),
    );

    context.read<WardrobeBloc>().add(
          WardrobeItemAdded(
            item,
            photoBytes: _photoBytes,
            photoName: _photoFile?.name ?? 'image.jpg',
          ),
        );
  }
}

class _PhotoSection extends StatelessWidget {
  final String locale;
  final Uint8List? imageBytes;
  final bool analyzing;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _PhotoSection({
    required this.locale,
    required this.imageBytes,
    required this.analyzing,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      height: 300,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.accentSoft,
            Color.lerp(palette.accentSoft, palette.surfaceAlt, 0.65)!,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageBytes != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(imageBytes!, fit: BoxFit.cover),
                Positioned(
                  top: 14,
                  right: 14,
                  child: IconButton.filledTonal(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                if (analyzing)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: 0.42),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppStrings.get('analyzingPhoto', locale),
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Colors.white,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 18,
                  bottom: 18,
                  child: AppPill(
                    label: AppStrings.get('changePhoto', locale),
                    icon: Icons.photo_camera_back_rounded,
                    selected: true,
                    onTap: analyzing ? null : onPick,
                  ),
                ),
              ],
            )
          : PressableScale(
              onTap: onPick,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.surface.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.line),
                    ),
                    child: const Text('📸', style: TextStyle(fontSize: 36)),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.get('tapToAddPhoto', locale),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.get('photoFirstHint', locale),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.get('photoHint', locale),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                          letterSpacing: 0.2,
                        ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            letterSpacing: 1.6,
            color: context.palette.muted,
          ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  final String label;
  final String colorName;
  final bool selected;
  final VoidCallback onTap;

  const _ColorChoice({
    required this.label,
    required this.colorName,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onTap,
      scale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : palette.surfaceAlt.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? palette.accent : palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorDot(colorName: colorName, size: 13),
            const SizedBox(width: 7),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 12,
                    color: palette.ink,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiStatusCard extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;

  const _AiStatusCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AtelierCard(
      padding: const EdgeInsets.all(16),
      shadow: false,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  final ClothingPhotoAnalysis analysis;
  final String locale;

  const _AnalysisCard({
    super.key,
    required this.analysis,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final confidence = (analysis.confidence * 100).round();

    return AtelierCard(
      padding: const EdgeInsets.all(18),
      shadow: false,
      border: Border.all(color: palette.accent.withValues(alpha: 0.3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: palette.heroGradient),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text('✨', style: TextStyle(fontSize: 19)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.get('aiRecognized', locale),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${AppStrings.get('aiConfidence', locale)} · $confidence%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: palette.muted,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              if (analysis.itemType != null)
                _AnalysisChip(
                  emoji: '🏷️',
                  label: itemTypeLabel(analysis.itemType, locale),
                ),
              if (analysis.category != null)
                _AnalysisChip(
                  emoji: '👗',
                  label: enumLabel(analysis.category, locale),
                ),
              if (analysis.color != null)
                _AnalysisChip(
                  emoji: '🎨',
                  label: enumLabel(analysis.color, locale),
                  colorName: analysis.color,
                ),
              if (analysis.style != null)
                _AnalysisChip(
                  emoji: '✨',
                  label: enumLabel(analysis.style, locale),
                ),
              if (analysis.material != null)
                _AnalysisChip(
                  emoji: '🧵',
                  label: enumLabel(analysis.material, locale),
                ),
              if (analysis.pattern != null)
                _AnalysisChip(
                  emoji: '🔷',
                  label: enumLabel(analysis.pattern, locale),
                ),
            ],
          ),
          if (analysis.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '${AppStrings.get('aiTags', locale)}: ${analysis.tags.take(5).join(' · ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: palette.muted,
                    fontSize: 9,
                    letterSpacing: 0.1,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnalysisChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String? colorName;

  const _AnalysisChip({required this.emoji, required this.label, this.colorName});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surfaceAlt.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 5),
          if (colorName != null) ...[
            ColorDot(colorName: colorName!, size: 10),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 11,
                  color: palette.ink,
                ),
          ),
        ],
      ),
    );
  }
}
