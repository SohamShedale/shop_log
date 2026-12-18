import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';
import 'package:shop_log/features/visits/presentation/bloc/visit_form_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/discard_visit_dialog.dart';
import 'package:shop_log/features/visits/presentation/widgets/log_visit_app_bar.dart';
import 'package:shop_log/features/visits/presentation/widgets/outcome_presets.dart';
import 'package:shop_log/features/visits/presentation/widgets/photo_attachment_card.dart';
import 'package:shop_log/features/visits/presentation/widgets/photo_source_sheet.dart';
import 'package:shop_log/features/visits/presentation/widgets/save_error_banner.dart';

class LogVisitPage extends StatefulWidget {
  const LogVisitPage({super.key});

  @override
  State<LogVisitPage> createState() => _LogVisitPageState();
}

class _LogVisitPageState extends State<LogVisitPage> {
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
      builder: (_) => const PhotoSourceSheet(),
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

  Future<void> _handleBack(VisitFormState state) async {
    if (state == VisitFormState.saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (_) => const DiscardVisitDialog(),
    );
    if (discard != true || !mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppRouter.pop(context);
    });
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
        canPop: _allowPop || state == VisitFormState.saved,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack(state);
        },
        child: Scaffold(
          appBar: LogVisitAppBar(
            saving: state == VisitFormState.saving,
            onSave: busy ? null : _submit,
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.gapMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppDimensions.gapMedium,
                  children: [
                    if (state == VisitFormState.failure) const SaveErrorBanner(),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppDimensions.gapSmall,
                      children: [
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
                        OutcomePresets(
                          selectedOutcome: _outcomeController.text.trim(),
                          enabled: !busy,
                          onSelected: (preset) => setState(() {
                            _outcomeController.text = preset;
                          }),
                        ),
                      ],
                    ),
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
                      minLines: AppDimensions.noteMinLines,
                      maxLines: AppDimensions.noteMaxLines,
                    ),
                    PhotoAttachmentCard(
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
