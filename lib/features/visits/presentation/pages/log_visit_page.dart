import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_radius.dart';
import 'package:shop_log/core/theme/tokens/app_spacing.dart';

import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';
import 'package:shop_log/features/visits/presentation/bloc/visit_form_bloc.dart';

class LogVisitPage extends StatefulWidget {
  const LogVisitPage({super.key});

  @override
  State<LogVisitPage> createState() => _LogVisitPageState();
}

class _LogVisitPageState extends State<LogVisitPage> {
  static const _quickOutcomes = [
    'Delivered stock',
    'Order placed',
    'Follow-up needed',
    'Shop closed',
  ];

  final _formKey = GlobalKey<FormState>();
  final _outcomeController = TextEditingController();
  String _shopName = '';
  String _outcome = '';
  String? _note;
  String? _photoPath;
  bool _capturingPhoto = false;
  bool _allowPop = false;

  @override
  void dispose() {
    _outcomeController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState!;
    if (!form.validate()) return;
    form.save();
    context.read<VisitFormBloc>().add(
      VisitFormSubmitted(
        shopName: _shopName,
        outcome: _outcome,
        note: _note,
        photoPath: _photoPath,
      ),
    );
  }

  Future<void> _choosePhotoSource() async {
    if (_capturingPhoto) return;
    final source = await showModalBottomSheet<VisitPhotoSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(VisitPhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(VisitPhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (!mounted || source == null) return;
    setState(() => _capturingPhoto = true);
    try {
      final path = await context.read<VisitPhotoCapturer>().capturePhoto(
        source: source,
      );
      if (!mounted || path == null) return;
      setState(() => _photoPath = path);
    } finally {
      if (mounted) setState(() => _capturingPhoto = false);
    }
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard visit?'),
        content: const Text('Your entered visit details will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  static FormFieldValidator<String> _required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<VisitFormBloc, VisitFormState>(
    listener: (context, state) {
      if (state == VisitFormState.saved) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) AppRouter.pop(context);
        });
      }
    },
    builder: (context, state) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final busy =
          state == VisitFormState.saving || state == VisitFormState.saved;
      return PopScope(
        canPop: _allowPop || state == VisitFormState.saved,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || state == VisitFormState.saving) return;
          final discard = await _confirmDiscard(context);
          if (!discard || !context.mounted) return;
          setState(() => _allowPop = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) AppRouter.pop(context);
          });
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Log a visit'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.gapSmall),
                child: TextButton(
                  onPressed: busy ? null : _submit,
                  child: Text(
                    state == VisitFormState.saving ? 'Saving…' : 'Save',
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gapMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  if (state == VisitFormState.failure) ...[
                    Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.errorContainer,
                          borderRadius: AppRadius.corner,
                        ),
                        child: Padding(
                          padding: AppSpacing.contentPadding,
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 20,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: AppSpacing.gapSmall),
                              Expanded(
                                child: Text(
                                  'Couldn’t save this visit. Please try again.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gapMedium),
                  ],
                  TextFormField(
                    enabled: !busy,
                    onSaved: (value) => _shopName = value!.trim(),
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _required('Enter the shop name.'),
                  ),
                  const SizedBox(height: AppSpacing.gapMedium),
                  TextFormField(
                    controller: _outcomeController,
                    enabled: !busy,
                    onChanged: (_) => setState(() {}),
                    onSaved: (value) => _outcome = value!.trim(),
                    decoration: const InputDecoration(
                      labelText: 'Outcome',
                      prefixIcon: Icon(Icons.fact_check_outlined),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: _required('Enter the visit outcome.'),
                  ),
                  const SizedBox(height: AppSpacing.gapSmall),
                  Wrap(
                    spacing: AppSpacing.gapSmall,
                    runSpacing: AppSpacing.gapSmall / 2,
                    children: [
                      for (final preset in _quickOutcomes)
                        ChoiceChip(
                          label: Text(preset),
                          selected: _outcomeController.text.trim() == preset,
                          shape: const StadiumBorder(),
                          showCheckmark: false,
                          onSelected: busy
                              ? null
                              : (_) => setState(() {
                                  _outcomeController.text = preset;
                                }),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gapMedium),
                  TextFormField(
                    enabled: !busy,
                    onSaved: (value) => _note = (value ?? '').trim().isEmpty
                        ? null
                        : value!.trim(),
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                    textAlignVertical: TextAlignVertical.center,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    minLines: 1,
                    maxLines: 4,
                  ),
                  const SizedBox(height: AppSpacing.gapMedium),
                  _PhotoAttachmentCard(
                    photoPath: _photoPath,
                    busy: busy || _capturingPhoto,
                    onCapture: _choosePhotoSource,
                    onRemove: () => setState(() => _photoPath = null),
                  ),
                ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _PhotoAttachmentCard extends StatelessWidget {
  const _PhotoAttachmentCard({
    required this.photoPath,
    required this.busy,
    required this.onCapture,
    required this.onRemove,
  });

  final String? photoPath;
  final bool busy;
  final VoidCallback onCapture;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (photoPath == null) {
      return Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.corner,
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onCapture,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gapMedium,
              vertical: AppSpacing.gapLarge,
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.add_a_photo_outlined,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.gapSmall),
                Text('Attach shop photo', style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  'Camera or gallery',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: AppRadius.corner,
              child: Image.file(
                File(photoPath!),
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: AppRadius.corner,
                  ),
                  child: const SizedBox(
                    height: 170,
                    child: Center(child: Text('Preview unavailable')),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.gapSmall),
              child: IconButton.filledTonal(
                onPressed: busy ? null : onRemove,
                tooltip: 'Remove photo',
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gapSmall),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
            onPressed: busy ? null : onCapture,
            icon: const Icon(Icons.add_a_photo_outlined, size: 18),
            label: const Text('Retake shop photo'),
          ),
        ),
      ],
    );
  }
}
