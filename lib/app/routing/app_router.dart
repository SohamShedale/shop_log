import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';
import 'package:shop_log/features/visits/presentation/bloc/visit_form_bloc.dart';
import 'package:shop_log/features/visits/presentation/pages/log_visit_page.dart';
import 'package:shop_log/features/visits/presentation/pages/today_visits_page.dart';

abstract final class AppRouter {
  static final Map<String, WidgetBuilder> routes = Map.unmodifiable({
    AppRouteNames.today: (BuildContext context) => BlocProvider(
      create: (context) => TodayVisitsBloc(
        context.read<GetTodayVisits>(),
        context.read<RetryVisitSync>(),
      )..add(const TodayVisitsRequested()),
      child: const TodayVisitsPage(),
    ),
    AppRouteNames.logVisit: (BuildContext context) => BlocProvider(
      create: (context) => VisitFormBloc(context.read<LogVisit>()),
      child: const LogVisitPage(),
    ),
  });

  static Future<T?> push<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) => Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);

  /// Returns whether the current route handled the request to go back.
  static Future<bool> pop<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) => Navigator.of(context).maybePop<T>(result);
}
