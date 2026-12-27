import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/modules/application/features/google_maps/domain/entities/searched_location_entity.dart';

import '../controller/search_location_cubit.dart';
import '../controller/search_location_states.dart';

class SearchedPlacesModel extends Equatable {
  final bool loadingSearchList;
  final List<LocationLatLngAndDisplayNameEntity> searchedPlaces;
  final String resultText;
  final bool hasSearchError;

  const SearchedPlacesModel({
    required this.loadingSearchList,
    required this.searchedPlaces,
    required this.resultText,
    required this.hasSearchError,
  });

  @override
  List<Object?> get props => [
    loadingSearchList,
    searchedPlaces,
    resultText,
    hasSearchError,
  ];
}

class SearchLocationScreen extends StatelessWidget {
  const SearchLocationScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final SearchLocationCubit cubit = navigationContext
        .read<SearchLocationCubit>();
    final ColorScheme colors = Theme.of(navigationContext).colorScheme;

    return BlocListener<SearchLocationCubit, SearchLocationStates>(
      listener: (BuildContext listenerContext, SearchLocationStates state) {
        if (state is GoToSearchedPlace) {
          listenerContext.pop(state.selectedPlace);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Find a place'),
          leading: IconButton(
            tooltip: 'Back to map',
            onPressed: navigationContext.pop,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search by place name or address',
                  style: Theme.of(navigationContext).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: cubit.controller,
                  textInputAction: TextInputAction.search,
                  keyboardType: TextInputType.streetAddress,
                  style: TextStyles.font14Regular(context: navigationContext),
                  cursorColor: ColorManager.appMainColor(
                    context: navigationContext,
                  ),
                  onChanged: (_) => cubit.clearSearchResults(),
                  onFieldSubmitted: (String value) =>
                      cubit.searchHandle(text: value),
                  decoration: InputDecoration(
                    hintText: 'For example, a street or neighborhood',
                    hintStyle: Theme.of(navigationContext).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                    filled: true,
                    fillColor: SharedFieldComponents.formFieldFillColor(
                      isEnabled: true,
                      context: navigationContext,
                    ),
                    enabledBorder: SharedFieldComponents.enableBorder(
                      context: navigationContext,
                      isValidField: true,
                    ),
                    focusedBorder: SharedFieldComponents.focusedBorder(
                      context: navigationContext,
                      isValidField: true,
                    ),
                    border: SharedFieldComponents.border(),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Search places',
                      onPressed: () =>
                          cubit.searchHandle(text: cubit.controller.text),
                      icon: Icon(
                        Icons.arrow_forward_rounded,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 4.w),
                  child: Text(
                    'Search data © OpenStreetMap contributors',
                    style: Theme.of(navigationContext).textTheme.labelSmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
                SizedBox(height: 14.h),
                Expanded(
                  child:
                      BlocSelector<
                        SearchLocationCubit,
                        SearchLocationStates,
                        SearchedPlacesModel
                      >(
                        selector: (SearchLocationStates state) =>
                            SearchedPlacesModel(
                              loadingSearchList: state.loadingSearchList,
                              searchedPlaces: state.searchedPlaces,
                              resultText: state.resultText,
                              hasSearchError: state.hasSearchError,
                            ),
                        builder:
                            (
                              BuildContext resultsContext,
                              SearchedPlacesModel model,
                            ) {
                              if (model.loadingSearchList) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    color: colors.primary,
                                  ),
                                );
                              }

                              if (model.searchedPlaces.isEmpty) {
                                return Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: 320.w,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          model.hasSearchError
                                              ? Icons.location_off_outlined
                                              : Icons.travel_explore_rounded,
                                          size: 42.r,
                                          color: model.hasSearchError
                                              ? colors.error
                                              : colors.primary,
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          model.resultText,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(resultsContext)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: colors.onSurfaceVariant,
                                              ),
                                        ),
                                        if (model.hasSearchError) ...[
                                          SizedBox(height: 12.h),
                                          OutlinedButton.icon(
                                            onPressed: () => cubit.searchHandle(
                                              text: cubit.controller.text,
                                            ),
                                            icon: const Icon(
                                              Icons.refresh_rounded,
                                            ),
                                            label: const Text('Try again'),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              }

                              return ListView.separated(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                itemCount: model.searchedPlaces.length,
                                separatorBuilder:
                                    (BuildContext context, int index) =>
                                        SizedBox(height: 8.h),
                                itemBuilder: (BuildContext context, int index) {
                                  final LocationLatLngAndDisplayNameEntity
                                  place = model.searchedPlaces[index];
                                  return Material(
                                    color: colors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: ListTile(
                                      minVerticalPadding: 12.h,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      onTap: () => cubit.goToSearchedPlace(
                                        searchedPlace: place,
                                      ),
                                      leading: Container(
                                        width: 42.r,
                                        height: 42.r,
                                        decoration: BoxDecoration(
                                          color: colors.primaryContainer,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.place_outlined,
                                          color: colors.onPrimaryContainer,
                                        ),
                                      ),
                                      title: Text(
                                        place.displayName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      trailing: Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 16.r,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
