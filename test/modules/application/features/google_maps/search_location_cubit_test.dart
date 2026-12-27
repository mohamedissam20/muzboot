import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/location_coordinates_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/controller/search_location_states.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/screen/search_location_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    ScreenUtil.configure(
      data: const MediaQueryData(size: Size(384, 805)),
      designSize: const Size(384, 805),
      splitScreenMode: false,
      minTextAdapt: false,
    );
  });

  test('blank and short searches make no repository request', () async {
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    await cubit.searchHandle(text: ' ');
    await cubit.searchHandle(text: 'Ca');

    expect(repository.queries, isEmpty);
    expect(cubit.state.loadingSearchList, isFalse);
    expect(cubit.state.resultText, 'Enter at least 3 characters.');
  });

  test('a newer search cancels and supersedes a stale response', () async {
    final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
    firstResponse = Completer();
    final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
    secondResponse = Completer();
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      searchResponses: [firstResponse, secondResponse],
    );
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    final Future<void> firstSearch = cubit.searchHandle(text: 'Cairo old');
    final CancelToken firstToken = repository.cancelTokens.single;
    final Future<void> secondSearch = cubit.searchHandle(text: 'Cairo new');

    expect(firstToken.isCancelled, isTrue);
    secondResponse.complete(Right([place('New Cairo')]));
    await secondSearch;
    firstResponse.complete(Right([place('Old Cairo')]));
    await firstSearch;

    expect(repository.queries, ['Cairo old', 'Cairo new']);
    expect(cubit.state.searchedPlaces.single.displayName, 'New Cairo');
    expect(cubit.state.loadingSearchList, isFalse);
  });

  test(
    'disposing during a search cancels it and ignores its late response',
    () async {
      final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
      response = Completer();
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
        searchResponses: [response],
      );
      final SearchLocationCubit cubit = createSearchCubit(repository);

      final Future<void> searchRequest = cubit.searchHandle(text: 'Cairo');
      final CancelToken cancelToken = repository.cancelTokens.single;

      await cubit.close();
      expect(cancelToken.isCancelled, isTrue);

      response.complete(Right([place('Late result')]));
      await searchRequest;
    },
  );

  testWidgets('typing clears results; explicit search submits the query', (
    tester,
  ) async {
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SearchLocationCubit>.value(
            value: cubit,
            child: const SearchLocationScreen(),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Cairo');
    expect(repository.queries, isEmpty);
    expect(find.byTooltip('Search places'), findsOneWidget);

    await tester.tap(find.byTooltip('Search places'));
    await tester.pump();
    await tester.pump();

    expect(repository.queries, ['Cairo']);
    expect(cubit.state.resultText, 'No places found.');
  });

  testWidgets('a failed search can be retried and recover', (tester) async {
    final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
    offlineResponse = Completer()
      ..complete(Left(UnknownFailure(message: 'Network unavailable.')));
    final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
    recoveredResponse = Completer()
      ..complete(Right([place('Fayoum, Egypt', lat: 29.3, lon: 30.8)]));
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
      searchResponses: [offlineResponse, recoveredResponse],
    );
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<SearchLocationCubit>.value(
            value: cubit,
            child: const SearchLocationScreen(),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'Fayoum');
    await tester.tap(find.byTooltip('Search places'));
    await tester.pumpAndSettle();

    expect(find.text('Network unavailable.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(repository.queries, ['Fayoum', 'Fayoum']);
    expect(find.text('Fayoum, Egypt'), findsOneWidget);
    expect(cubit.state.hasSearchError, isFalse);
  });

  testWidgets('search controls remain accessible on a small dark screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true),
        home: Scaffold(
          body: BlocProvider<SearchLocationCubit>.value(
            value: cubit,
            child: const SearchLocationScreen(),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Back to map'), findsOneWidget);
    expect(find.byTooltip('Search places'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'choosing a result returns its full location through navigation',
    (tester) async {
      final LocationLatLngAndDisplayNameEntity expectedPlace = place(
        'Fayoum, Egypt',
        lat: 29.3,
        lon: 30.8,
      );
      final Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
      searchResponse = Completer()..complete(Right([expectedPlace]));
      final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository(
        searchResponses: [searchResponse],
      );
      final SearchLocationCubit cubit = createSearchCubit(repository);
      final Completer<LocationLatLngAndDisplayNameEntity> returnedPlace =
          Completer();
      final GoRouter router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (BuildContext context, GoRouterState state) => Scaffold(
              body: Builder(
                builder: (BuildContext buttonContext) => ElevatedButton(
                  onPressed: () async {
                    final Object? result = await buttonContext.push<Object?>(
                      '/search',
                    );
                    if (result is LocationLatLngAndDisplayNameEntity &&
                        !returnedPlace.isCompleted) {
                      returnedPlace.complete(result);
                    }
                  },
                  child: const Text('Open search'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/search',
            builder: (BuildContext context, GoRouterState state) =>
                const SearchLocationScreen(),
          ),
        ],
      );
      addTearDown(() async {
        router.dispose();
        await cubit.close();
      });

      await tester.pumpWidget(
        BlocProvider<SearchLocationCubit>.value(
          value: cubit,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.tap(find.text('Open search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Fayoum');
      await tester.tap(find.byTooltip('Search places'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fayoum, Egypt'));
      await tester.pumpAndSettle();

      final LocationLatLngAndDisplayNameEntity actualPlace =
          await returnedPlace.future;
      expect(actualPlace, expectedPlace);
    },
  );

  test('selecting a result emits the complete place result', () async {
    final FakeGoogleMapsRepository repository = FakeGoogleMapsRepository();
    final SearchLocationCubit cubit = createSearchCubit(repository);
    addTearDown(cubit.close);

    final LocationLatLngAndDisplayNameEntity searchedPlace = place(
      'Fayoum, Egypt',
      lat: 29.3,
      lon: 30.8,
    );
    final Future<SearchLocationStates> selectedState = cubit.stream.first;
    cubit.goToSearchedPlace(searchedPlace: searchedPlace);

    final SearchLocationStates state = await selectedState;
    expect(state, isA<GoToSearchedPlace>());
    final LocationLatLngAndDisplayNameEntity selectedPlace =
        (state as GoToSearchedPlace).selectedPlace;
    expect(selectedPlace.lat, 29.3);
    expect(selectedPlace.lon, 30.8);
    expect(selectedPlace.displayName, 'Fayoum, Egypt');
  });
}

SearchLocationCubit createSearchCubit(FakeGoogleMapsRepository repository) =>
    SearchLocationCubit(
      getSearchedPlacesUseCase: GetSearchedPlacesUseCase(
        repoAbstraction: repository,
      ),
    );

LocationLatLngAndDisplayNameEntity place(
  String name, {
  num lat = 30.1,
  num lon = 31.2,
}) => LocationLatLngAndDisplayNameEntity(lat: lat, lon: lon, displayName: name);

class FakeGoogleMapsRepository implements GoogleMapsRepoAbstraction {
  FakeGoogleMapsRepository({this.searchResponses = const []});

  final List<
    Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  >
  searchResponses;
  final List<String> queries = [];
  final List<CancelToken> cancelTokens = [];

  @override
  Future<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>
  getSearchedPlaces({
    required String searchText,
    required CancelToken cancelToken,
  }) {
    queries.add(searchText);
    cancelTokens.add(cancelToken);
    if (queries.length <= searchResponses.length) {
      return searchResponses[queries.length - 1].future;
    }
    return Future.value(const Right([]));
  }

  @override
  Future<Either<Failure, String>> getPlaceName({
    required LocationCoordinatesEntity currentLocation,
    required CancelToken cancelToken,
  }) async => const Right('Cairo, Egypt');

  @override
  Future<Either<Failure, LocationCoordinatesEntity>>
  getUserCurrentPosition() async =>
      const Left(UnknownFailure(message: 'not used'));

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}
