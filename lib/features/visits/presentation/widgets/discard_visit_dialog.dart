import 'package:material_ui/material_ui.dart';

class DiscardVisitDialog extends StatelessWidget {
  const DiscardVisitDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Discard visit?'),
    content: const Text('Your entered visit details will be lost.'),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Keep editing'),
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text('Discard'),
      ),
    ],
  );
}
