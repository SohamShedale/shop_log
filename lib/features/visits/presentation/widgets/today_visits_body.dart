import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/centered_message.dart';
import 'package:shop_log/features/visits/presentation/widgets/visits_content.dart';

class TodayVisitsBody extends StatelessWidget {
  const TodayVisitsBody({
    required this.filter,
    required this.onFilterChanged,
    super.key,
  });

  final VisitListFilter filter;
  final ValueChanged<VisitListFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) {
          final colors = Theme.of(context).colorScheme;
          return switch (state) {
            TodayVisitsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            TodayVisitsEmpty() => CenteredMessage(
              icon: Icons.storefront_outlined,
              iconBackground: colors.primaryContainer,
              iconColor: colors.onPrimaryContainer,
              title: 'No visits logged today',
              subtitle: 'Tap Log a visit to record your first stop.',
            ),
            TodayVisitsFailure() => CenteredMessage(
              icon: Icons.cloud_off_outlined,
              iconBackground: colors.errorContainer,
              iconColor: colors.onErrorContainer,
              title: 'Couldn’t load today’s visits.',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(shape: AppDimensions.pillShape),
                onPressed: () => context.read<TodayVisitsBloc>().add(
                  const TodayVisitsRequested(),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ),
            TodayVisitsData(:final visits) => VisitsContent(
              visits: visits,
              filter: filter,
              onFilterChanged: onFilterChanged,
            ),
          };
        },
      );
}
