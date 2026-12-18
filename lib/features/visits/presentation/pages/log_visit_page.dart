import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_spacing.dart';

class LogVisitPage extends StatelessWidget {
  const LogVisitPage({super.key});

  static FormFieldValidator<String> _required(String message) =>
      (value) => value == null || value.trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Log a visit')),
    body: SafeArea(
      child: Form(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.gapMedium),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Shop name'),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: _required('Enter the shop name.'),
            ),
            const SizedBox(height: AppSpacing.gapMedium),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Outcome'),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: _required('Enter the visit outcome.'),
            ),
            const SizedBox(height: AppSpacing.gapMedium),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              textCapitalization: TextCapitalization.sentences,
              keyboardType: TextInputType.multiline,
              minLines: 2,
              maxLines: null,
            ),
          ],
        ),
      ),
    ),
  );
}
