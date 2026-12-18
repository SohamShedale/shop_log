import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/widgets/retry_sync_button.dart';

class TodayVisitsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TodayVisitsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text("Today's visits"),
    centerTitle: false,
    actions: [
      BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) {
          if (state is! TodayVisitsData) return const SizedBox.shrink();
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.hasUnsynced) RetrySyncButton(retrying: state.retrying),
              IconButton(
                tooltip: 'Refresh',
                onPressed: () => context.read<TodayVisitsBloc>().add(
                  const TodayVisitsRefreshed(),
                ),
                icon: const Icon(Icons.refresh),
              ),
            ],
          );
        },
      ),
    ],
  );
}
