import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';

class LogVisitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LogVisitAppBar({required this.saving, required this.onSave, super.key});

  final bool saving;
  final VoidCallback? onSave;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('Log a visit'),
    actions: [
      Padding(
        padding: AppDimensions.appBarActionPadding,
        child: TextButton(
          onPressed: onSave,
          child: Text(saving ? 'Saving…' : 'Save'),
        ),
      ),
    ],
  );
}
