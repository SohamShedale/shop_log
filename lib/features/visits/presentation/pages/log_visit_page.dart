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
  final _formKey = GlobalKey<FormState>();
  String _shopName = '';
  String _outcome = '';
  String? _note;
  String? _photoPath;
  bool _capturingPhoto = false;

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

  Future<void> _attachPhoto() async {
    if (_capturingPhoto) return;
    setState(() => _capturingPhoto = true);
    try {
      final path = await context.read<VisitPhotoCapturer>().capturePhoto();
      if (!mounted || path == null) return;
      setState(() => _photoPath = path);
    } finally {
      if (mounted) setState(() => _capturingPhoto = false);
    }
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
      final busy =
          state == VisitFormState.saving || state == VisitFormState.saved;
      return PopScope(
        canPop: state != VisitFormState.saving,
        child: Scaffold(
          appBar: AppBar(title: const Text('Log a visit')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.gapMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      enabled: !busy,
                      onSaved: (value) => _shopName = value!.trim(),
                      decoration: const InputDecoration(labelText: 'Shop name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: _required('Enter the shop name.'),
                    ),
                    const SizedBox(height: AppSpacing.gapMedium),
                    TextFormField(
                      enabled: !busy,
                      onSaved: (value) => _outcome = value!.trim(),
                      decoration: const InputDecoration(labelText: 'Outcome'),
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: _required('Enter the visit outcome.'),
                    ),
                    const SizedBox(height: AppSpacing.gapMedium),
                    TextFormField(
                      enabled: !busy,
                      onSaved: (value) => _note = (value ?? '').trim().isEmpty
                          ? null
                          : value!.trim(),
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: null,
                    ),
                    const SizedBox(height: AppSpacing.gapMedium),
                    if (_photoPath != null) ...[
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          ClipRRect(
                            borderRadius: AppRadius.corner,
                            child: Image.file(
                              File(_photoPath!),
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                height: 160,
                                child: Center(
                                  child: Text('Preview unavailable'),
                                ),
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: busy
                                ? null
                                : () => setState(() => _photoPath = null),
                            tooltip: 'Remove photo',
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gapSmall),
                    ],
                    OutlinedButton.icon(
                      onPressed: busy || _capturingPhoto ? null : _attachPhoto,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(
                        _photoPath == null
                            ? 'Attach shop photo'
                            : 'Retake shop photo',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gapLarge),
                    if (state == VisitFormState.failure)
                      Semantics(
                        liveRegion: true,
                        child: const Text(
                          'Couldn’t save this visit. Please try again.',
                        ),
                      ),
                    FilledButton(
                      onPressed: busy ? null : _submit,
                      child: Text(
                        state == VisitFormState.saving
                            ? 'Saving…'
                            : 'Save visit',
                      ),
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
