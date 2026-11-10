import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/features/google_maps/domain/repository_abstraction/google_maps_repo_abstraction.dart';
import 'package:shopping/user/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/user/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/search/controller/search_location_states.dart';
import 'package:shopping/user/features/google_maps/presentation/search/screen/search_location_screen.dart';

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
    final repository = _FakeGoogleMapsRepository();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);

    await cubit.searchHandle(text: ' ');
    await cubit.searchHandle(text: 'Ca');

    expect(repository.queries, isEmpty);
    expect(cubit.state.loadingSearchList, isFalse);
    expect(cubit.state.resultText, 'type at least 3 characters');
  });

  test('a newer search cancels and supersedes a stale response', () async {
    final firstResponse =
        Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>();
    final secondResponse =
        Completer<Either<Failure, List<LocationLatLngAndDisplayNameEntity>>>();
    final repository = _FakeGoogleMapsRepository(
      searchResponses: [firstResponse, secondResponse],
    );
    final cubit = _cubit(repository);
    addTearDown(cubit.close);

    final firstSearch = cubit.searchHandle(text: 'Cairo old');
    final firstToken = repository.cancelTokens.single;
    final secondSearch = cubit.searchHandle(text: 'Cairo new');

    expect(firstToken.isCancelled, isTrue);
    secondResponse.complete(Right([_place('New Cairo')]));
    await secondSearch;
    firstResponse.complete(Right([_place('Old Cairo')]));
    await firstSearch;

    expect(repository.queries, ['Cairo old', 'Cairo new']);
    expect(cubit.state.searchedPlaces.single.displayName, 'New Cairo');
    expect(cubit.state.loadingSearchList, isFalse);
  });

  testWidgets('typing clears results; explicit search submits the query', (
    tester,
  ) async {
    final repository = _FakeGoogleMapsRepository();
    final cubit = _cubit(repository);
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
    expect(cubit.state.resultText, 'no results found');
  });

  test('selecting a result emits a distinct typed map position', () async {
    final repository = _FakeGoogleMapsRepository();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    final emitted = <Object>[];
    final subscription = cubit.stream.listen(emitted.add);
    addTearDown(subscription.cancel);

    final place = _place('Fayoum, Egypt', lat: 29.3, lon: 30.8);
    await cubit.goToSearchedPlace(searchedPlace: place);

    expect(emitted.single, isA<GoToSearchedPlace>());
    expect(
      (emitted.single as GoToSearchedPlace).searchedPlacePosition,
      const LatLng(29.3, 30.8),
    );
  });
}

SearchLocationCubit _cubit(_FakeGoogleMapsRepository repository) =>
    SearchLocationCubit(
      getSearchedPlacesUseCase: GetSearchedPlacesUseCase(
        repoAbstraction: repository,
      ),
    );

LocationLatLngAndDisplayNameEntity _place(
  String name, {
  num lat = 30.1,
  num lon = 31.2,
}) => LocationLatLngAndDisplayNameEntity(lat: lat, lon: lon, displayName: name);

class _FakeGoogleMapsRepository implements GoogleMapsRepoAbstraction {
  _FakeGoogleMapsRepository({this.searchResponses = const []});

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
    required LatLng currentLocation,
    required CancelToken cancelToken,
  }) async => const Right('Cairo, Egypt');

  @override
  Future<Either<Failure, Position>> getUserCurrentPosition() async =>
      Left(UnknownFailure(message: 'not used'));

  @override
  Future<Either<Failure, Unit>> updateLocation({
    required LocationLatLngAndDisplayNameEntity
    locationLatLngAndDisplayNameEntity,
    required String userId,
    required CancelToken cancelToken,
  }) async => const Right(unit);
}
