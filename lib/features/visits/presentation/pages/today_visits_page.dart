import 'package:material_ui/material_ui.dart';

import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/app/routing/app_router.dart';

class TodayVisitsPage extends StatelessWidget {
  const TodayVisitsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Today's visits")),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => AppRouter.push<void>(context, AppRouteNames.logVisit),
      icon: const Icon(Icons.add),
      label: const Text('Log a visit'),
    ),
  );
}
