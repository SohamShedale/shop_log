import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class RetrySyncButton extends StatelessWidget {
  const RetrySyncButton({required this.retrying, super.key});

  final bool retrying;

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppDimensions.appBarActionPadding,
    child: FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        shape: AppDimensions.pillShape,
        visualDensity: VisualDensity.compact,
      ),
      onPressed: retrying
          ? null
          : () => context.read<TodayVisitsBloc>().add(
              const TodayVisitsRetryRequested(),
            ),
      icon: retrying
          ? const SizedBox(
              width: AppDimensions.spinnerSmall,
              height: AppDimensions.spinnerSmall,
              child: CircularProgressIndicator(
                strokeWidth: AppDimensions.strokeThin,
              ),
            )
          : const Icon(Icons.sync, size: AppDimensions.iconMedium),
      label: Text(retrying ? 'Retrying…' : 'Retry sync'),
    ),
  );
}
