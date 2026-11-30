import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../../domain/entities/clothing_item.dart';
import '../../domain/repositories/wardrobe_repository.dart';
import '../bloc/wardrobe_bloc.dart';

class ItemDetailPage extends StatefulWidget {
  final String itemId;

  const ItemDetailPage({super.key, required this.itemId});

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  ClothingItem? _item;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    try {
      final repo = getIt<WardrobeRepository>();
      final item = await repo.getItem(widget.itemId);
      if (!mounted) return;
      setState(() {
        _item = item;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = describeError(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;

    return BlocProvider(
      create: (_) => getIt<WardrobeBloc>(),
      child: Builder(
        builder: (blocContext) => Scaffold(
          backgroundColor: Colors.transparent,
          body: _loading
              ? const _DetailLoading()
              : _error != null
                  ? _DetailError(message: _error!, onRetry: _loadItem)
                  : _item == null
                      ? EmptyState(
                          emoji: '🪝',
                          title: AppStrings.get('itemNotFound', locale),
                          action: BrandButton(
                            label: AppStrings.get('retry', locale),
                            expanded: false,
                            small: true,
                            onPressed: _loadItem,
                          ),
                        )
                      : _buildContent(blocContext, locale, palette),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String locale, AppPalette palette) {
    final item = _item!;
    final visual = visualForCategory(item.category);

    return BlocListener<WardrobeBloc, WardrobeState>(
      listener: (context, state) {
        if (state is WardrobeItemActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.get(state.message, locale))),
          );
          if (state.message == 'itemDeleted') {
            if (context.canPop()) context.pop();
          } else {
            _loadItem();
          }
        } else if (state is WardrobeError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 430,
            pinned: true,
            leadingWidth: 68,
            backgroundColor: palette.background,
            surfaceTintColor: Colors.transparent,
            foregroundColor: palette.ink,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _FloatingIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => context.pop(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: _FloatingIconButton(
                  icon: Icons.delete_outline_rounded,
                  onTap: () => _confirmDelete(context, locale),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CategoryArtwork(
                    category: item.category,
                    imageUrl: item.imageUrl,
                    heroTag: 'item-${item.id}',
                    radius: 0,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.34),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.12),
                          ],
                          stops: const [0, 0.28, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    bottom: 54,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(visual.emoji, style: const TextStyle(fontSize: 15)),
                          const SizedBox(width: 7),
                          Text(
                            enumLabel(item.category, locale),
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: const Color(0xFF221812),
                                  fontSize: 12,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
              ),
              child: Transform.translate(
                offset: const Offset(0, -30),
                child: PageFrame(
                  maxWidth: 980,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AtelierCard(
                          padding: const EdgeInsets.all(26),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: Theme.of(context).textTheme.headlineLarge,
                                        ),
                                        if (item.brand != null && item.brand!.isNotEmpty) ...[
                                          const SizedBox(height: 6),
                                          Text(
                                            item.brand!,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  color: palette.muted,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  if (item.isFavorite)
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: palette.accentSoft,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.favorite_rounded,
                                        color: palette.accent,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppStrings.get('addedOn', locale).replaceAll(
                                      '{date}',
                                      DateFormat.yMMMd(locale == 'ru' ? 'ru_RU' : 'en_US')
                                          .format(item.createdAt.toLocal()),
                                    ),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: palette.muted,
                                    ),
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _PropertyChip(
                                    icon: Icons.wb_sunny_outlined,
                                    label: enumLabel(item.season, locale),
                                  ),
                                  _PropertyChip(
                                    icon: Icons.style_outlined,
                                    label: enumLabel(item.style, locale),
                                  ),
                                  _PropertyChip(
                                    icon: Icons.palette_outlined,
                                    label: enumLabel(item.color, locale),
                                  ),
                                  _PropertyChip(
                                    icon: Icons.texture_rounded,
                                    label: enumLabel(item.pattern, locale),
                                  ),
                                  _PropertyChip(
                                    icon: Icons.layers_outlined,
                                    label: enumLabel(item.material, locale),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.repeat_rounded,
                                label: AppStrings.get('worn', locale),
                                value: '${item.wearCount}',
                                accent: palette.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.event_available_outlined,
                                label: AppStrings.get('lastWorn', locale),
                                value: item.lastWornAt != null
                                    ? DateFormat.MMMd(locale == 'ru' ? 'ru_RU' : 'en_US')
                                        .format(item.lastWornAt!.toLocal())
                                    : AppStrings.get('never', locale),
                                accent: palette.sage,
                              ),
                            ),
                          ],
                        ),
                        if ((item.notes ?? '').isNotEmpty) ...[
                          const SizedBox(height: 16),
                          AtelierCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('📝', style: TextStyle(fontSize: 18)),
                                    const SizedBox(width: 10),
                                    Text(
                                      AppStrings.get('notes', locale),
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.notes!,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        height: 1.6,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (item.tags.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final tag in item.tags)
                                AppPill(label: '#$tag', compact: true),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),
                        BrandButton(
                          label: AppStrings.get(
                            (item.imageUrl?.isNotEmpty ?? false) ? 'replacePhoto' : 'addPhoto',
                            locale,
                          ),
                          icon: Icons.photo_camera_back_rounded,
                          secondary: true,
                          onPressed: () => _uploadPhoto(context),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: () => _confirmDelete(context, locale),
                          icon: Icon(Icons.delete_outline_rounded, color: palette.danger),
                          label: Text(
                            AppStrings.get('deleteItem', locale),
                            style: TextStyle(color: palette.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadPhoto(BuildContext context) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1400, imageQuality: 88);
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (!context.mounted) return;
    context.read<WardrobeBloc>().add(
          WardrobePhotoUploaded(
            widget.itemId,
            fileBytes: bytes,
            fileName: image.name,
          ),
        );
  }

  void _confirmDelete(BuildContext context, String locale) {
    final palette = context.palette;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get('deleteItem', locale)),
        content: Text('${AppStrings.get('deleteConfirm', locale)} "${_item!.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.get('cancel', locale)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.danger),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<WardrobeBloc>().add(WardrobeItemDeleted(widget.itemId));
            },
            child: Text(AppStrings.get('delete', locale)),
          ),
        ],
      ),
    );
  }
}

class _PropertyChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PropertyChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: palette.muted),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 12,
                  color: palette.ink,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AtelierCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: accent),
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
          ),
        ],
      ),
    );
  }
}

class _FloatingIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FloatingIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: const Color(0xFF221812)),
        ),
      ),
    );
  }
}

class _DetailLoading extends StatelessWidget {
  const _DetailLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: BrandLoader());
  }
}

class _DetailError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DetailError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      emoji: '🧵',
      title: AppStrings.get('somethingWentWrong', context.watch<LocaleCubit>().state),
      message: message,
      action: BrandButton(
        label: AppStrings.get('retry', context.watch<LocaleCubit>().state),
        expanded: false,
        small: true,
        onPressed: onRetry,
      ),
    );
  }
}
