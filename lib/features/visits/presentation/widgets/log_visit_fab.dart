import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/theme/tokens/app_dimensions.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class LogVisitFab extends StatelessWidget {
  const LogVisitFab({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppDimensions.compactFabHeight,
    child: FloatingActionButton.extended(
      shape: AppDimensions.pillShape,
      extendedPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.gapMedium,
      ),
      elevation: AppDimensions.compactFabElevation,
      onPressed: () async {
        await AppRouter.push<void>(context, AppRouteNames.logVisit);
        if (context.mounted) {
          context.read<TodayVisitsBloc>().add(const TodayVisitsRefreshed());
        }
      },
      icon: const Icon(Icons.add, size: AppDimensions.iconStandard),
      label: const Text('Log a visit'),
    ),
  );
}
