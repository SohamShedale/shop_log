import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_log/app/routing/app_route_names.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/theme/tokens/app_spacing.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class TodayVisitsPage extends StatelessWidget {
  const TodayVisitsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text("Today's visits")),
    body: SafeArea(
      child: BlocBuilder<TodayVisitsBloc, TodayVisitsState>(
        builder: (context, state) => switch (state) {
          TodayVisitsLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          TodayVisitsEmpty() => const _CenteredMessage(
            title: 'No visits logged today',
            subtitle: 'Tap Log a visit to record your first stop.',
          ),
          TodayVisitsFailure() => _CenteredMessage(
            title: 'Couldn’t load today’s visits.',
            action: FilledButton(
              onPressed: () => context.read<TodayVisitsBloc>().add(
                const TodayVisitsRequested(),
              ),
              child: const Text('Try again'),
            ),
          ),
          TodayVisitsData(:final visits) => _VisitList(visits: visits),
        },
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => AppRouter.push<void>(context, AppRouteNames.logVisit),
      icon: const Icon(Icons.add),
      label: const Text('Log a visit'),
    ),
  );
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gapLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              Text(
                subtitle!,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.gapMedium),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _VisitList extends StatelessWidget {
  const _VisitList({required this.visits});

  final List<Visit> visits;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.gapMedium,
      AppSpacing.gapMedium,
      AppSpacing.gapMedium,
      AppSpacing.gapLarge * 3,
    ),
    itemCount: visits.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gapSmall),
    itemBuilder: (context, index) => _VisitCard(visit: visits[index]),
  );
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});

  final Visit visit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final note = visit.note;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gapMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(visit.shopName, style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.gapSmall / 2),
            Text(visit.outcome, style: textTheme.bodyMedium),
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.gapSmall),
              Text(note, style: textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
