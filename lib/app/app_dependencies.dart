import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_log/core/permissions/permission_service.dart';
import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/datasources/local_visit_photo_capturer.dart';
import 'package:shop_log/features/visits/data/datasources/local_visit_sync_stub.dart';
import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/data/repositories/stored_visit_repository.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';

class AppDependencies extends StatelessWidget {
  const AppDependencies({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<VisitRepository>(
        create: (_) => StoredVisitRepository(
          VisitLocalDataSource(PreferencesService(SharedPreferencesAsync())),
          LocalVisitSyncStub(),
        ),
      ),
      RepositoryProvider<LogVisit>(
        create: (context) => LogVisit(context.read<VisitRepository>()),
      ),
      RepositoryProvider<GetTodayVisits>(
        create: (context) => GetTodayVisits(context.read<VisitRepository>()),
      ),
      RepositoryProvider<RetryVisitSync>(
        create: (context) => RetryVisitSync(context.read<VisitRepository>()),
      ),
      RepositoryProvider<PermissionService>(
        create: (_) => const DevicePermissionService(),
      ),
      RepositoryProvider<VisitPhotoCapturer>(
        create: (context) =>
            LocalVisitPhotoCapturer(context.read<PermissionService>()),
      ),
    ],
    child: child,
  );
}
