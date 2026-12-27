import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/use_cases/get_searched_places_use_case.dart';
import 'package:shopping/user/modules/application/features/google_maps/presentation/search/controller/search_location_states.dart';

import 'handlers/search_location_handler.dart';

class SearchLocationCubit extends Cubit<SearchLocationStates> {
  final GetSearchedPlacesUseCase getSearchedPlacesUseCase;

  late final SearchLocationHandler searchLocationHandler;

  SearchLocationCubit({required this.getSearchedPlacesUseCase})
    : super(SearchLocationStates.initial()) {
    searchLocationHandler = SearchLocationHandler(
      this,
      getSearchedPlacesUseCase: getSearchedPlacesUseCase,
    );
  }

  TextEditingController controller = TextEditingController();

  @override
  void emit(SearchLocationStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    searchLocationHandler.dispose();
    controller.dispose();
    await super.close();
  }

  Future<void> searchHandle({required String text}) =>
      searchLocationHandler.searchHandle(text: text);

  void clearSearchResults() => searchLocationHandler.clearSearchResults();

  void goToSearchedPlace({
    required LocationLatLngAndDisplayNameEntity searchedPlace,
  }) => searchLocationHandler.goToSearchedPlace(searchedPlace: searchedPlace);
}
