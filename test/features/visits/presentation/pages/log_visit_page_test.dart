import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/services/visit_photo_capturer.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';

class _Repository extends Mock implements VisitRepository {}

class _PhotoCapturer extends Mock implements VisitPhotoCapturer {}

void main() {
  late _Repository repo;
  late _PhotoCapturer photoCapturer;
  setUpAll(() {
    registerFallbackValue(VisitPhotoSource.camera);
  });
  setUp(() {
    repo = _Repository();
    photoCapturer = _PhotoCapturer();
    when(() => repo.readVisits()).thenAnswer((_) async => []);
    when(() => repo.visitChanges).thenAnswer((_) => const Stream.empty());
    when(
      () => photoCapturer.capturePhoto(source: any(named: 'source')),
    ).thenAnswer((_) async => null);
  });
  Future<void> openForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LogVisit>.value(value: LogVisit(repo)),
          RepositoryProvider<GetTodayVisits>.value(value: GetTodayVisits(repo)),
          RepositoryProvider<RetryVisitSync>.value(value: RetryVisitSync(repo)),
          RepositoryProvider<VisitPhotoCapturer>.value(value: photoCapturer),
        ],
        child: MaterialApp(routes: AppRouter.routes),
      ),
    );
    await tester.tap(find.text('Log a visit'));
    await tester.pumpAndSettle();
  }

  testWidgets('requires nonblank shop and outcome and accepts an empty note', (
    tester,
  ) async {
    await openForm(tester);
    final form = tester.state<FormState>(find.byType(Form));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   ');
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter the shop name.'), findsOneWidget);
    expect(find.text('Enter the visit outcome.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'Corner Shop');
    await tester.enterText(fields.at(1), 'Owner requested a follow-up');
    expect(form.validate(), isTrue);
  });

  testWidgets(
    'retains fields on failure and returns after a successful retry',
    (tester) async {
      final write = Completer<Visit>();
      final visit = Visit(
        id: '1',
        createdAt: DateTime.utc(2026),
        shopName: 'Market',
        outcome: 'Open',
        note: 'Restocked',
      );
      Future<Visit> save() =>
          repo.logVisit(shopName: 'Market', outcome: 'Open', note: 'Restocked');
      when(save).thenAnswer((_) => write.future);
      when(() => repo.syncVisit('1')).thenAnswer((_) async {});
      await openForm(tester);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), ' Market ');
      await tester.enterText(fields.at(1), 'Open');
      await tester.enterText(fields.at(2), 'Restocked');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNull,
      );
      write.completeError(StateError('disk full'));
      await tester.pumpAndSettle();
      expect(find.text('Restocked'), findsOneWidget);
      expect(find.textContaining('Couldn’t save'), findsOneWidget);
      when(save).thenAnswer((_) async => visit);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text("Today's visits"), findsOneWidget);
      verify(save).called(2);
    },
  );

  testWidgets('attaches shop photo from camera or gallery and passes path', (
    tester,
  ) async {
    const capturedPath = '/tmp/nonexistent_shop_front.jpg';
    final visit = Visit(
      id: '2',
      createdAt: DateTime.utc(2026),
      shopName: 'Market',
      outcome: 'Open',
      photoPath: capturedPath,
    );
    when(
      () => photoCapturer.capturePhoto(source: VisitPhotoSource.gallery),
    ).thenAnswer((_) async => capturedPath);
    when(
      () => repo.logVisit(
        shopName: 'Market',
        outcome: 'Open',
        note: null,
        photoPath: capturedPath,
      ),
    ).thenAnswer((_) async => visit);
    when(() => repo.syncVisit('2')).thenAnswer((_) async {});

    await openForm(tester);
    await tester.ensureVisible(find.text('Attach shop photo'));
    await tester.tap(find.text('Attach shop photo'));
    await tester.pumpAndSettle();

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);

    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Retake shop photo'), findsOneWidget);
    expect(find.byTooltip('Remove photo'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Market');
    await tester.enterText(fields.at(1), 'Open');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    verify(
      () => repo.logVisit(
        shopName: 'Market',
        outcome: 'Open',
        note: null,
        photoPath: capturedPath,
      ),
    ).called(1);
  });

  testWidgets('quick-pick outcome chip fills the outcome field', (
    tester,
  ) async {
    await openForm(tester);
    await tester.tap(find.text('Order placed'));
    await tester.pumpAndSettle();

    final outcomeField = tester.widget<TextFormField>(
      find.byType(TextFormField).at(1),
    );
    expect(outcomeField.controller?.text, 'Order placed');
  });

  testWidgets('shows discard dialog on back and keeps editing when cancelled', (
    tester,
  ) async {
    await openForm(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Discard visit?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Log a visit'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text("Today's visits"), findsOneWidget);
  });
}
