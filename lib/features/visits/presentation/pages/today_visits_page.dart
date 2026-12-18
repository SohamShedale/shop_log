import 'package:material_ui/material_ui.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/presentation/widgets/log_visit_fab.dart';
import 'package:shop_log/features/visits/presentation/widgets/today_visits_app_bar.dart';
import 'package:shop_log/features/visits/presentation/widgets/today_visits_body.dart';

class TodayVisitsPage extends StatefulWidget {
  const TodayVisitsPage({super.key});

  @override
  State<TodayVisitsPage> createState() => _TodayVisitsPageState();
}

class _TodayVisitsPageState extends State<TodayVisitsPage> {
  VisitListFilter _filter = VisitListFilter.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TodayVisitsAppBar(),
    body: SafeArea(
      child: TodayVisitsBody(
        filter: _filter,
        onFilterChanged: (next) => setState(() => _filter = next),
      ),
    ),
    floatingActionButton: const LogVisitFab(),
  );
}
