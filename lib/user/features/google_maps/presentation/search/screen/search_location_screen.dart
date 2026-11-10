import 'dart:io';
import 'package:conditional_builder_null_safety/conditional_builder_null_safety.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/if_text_big_then_slide.dart';
import '../../../../../core/utils/app_constants.dart';
import '../../../../../core/text_form_fields/shared_field_components.dart';
import '../../../../../core/utils/color_manager.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../domain/entities/searched_location_entity.dart';
import '../controller/search_location_cubit.dart';
import '../controller/search_location_states.dart';

class SearchedPlacesModel extends Equatable {
  final bool loadingSearchList;
  final List<LocationLatLngAndDisplayNameEntity> searchedPlaces;
  final String resultText;

  const SearchedPlacesModel({
    required this.loadingSearchList,
    required this.searchedPlaces,
    required this.resultText,
  });

  @override
  List<Object?> get props => [loadingSearchList, searchedPlaces, resultText];
}

class SearchLocationScreen extends StatelessWidget {
  const SearchLocationScreen({super.key});

  @override
  Widget build(BuildContext navigationContext) {
    final SearchLocationCubit cubit = navigationContext
        .read<SearchLocationCubit>();

    return BlocListener<SearchLocationCubit, SearchLocationStates>(
      listener: (BuildContext listenerContext, SearchLocationStates state) {
        if (state is GoToSearchedPlace) {
          listenerContext.pop(state.searchedPlacePosition);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              navigationContext.pop();
            },
            padding: EdgeInsetsDirectional.zero,
            icon: Icon(
              Icons.arrow_back_ios,
              size: 24.r,
              color: ColorManager.themeReverseColor(context: navigationContext),
            ),
          ),
          title: Text("Search Places"),
        ),
        body: Padding(
          padding: EdgeInsets.all(8.0.r),
          child: Column(
            children: [
              TextFormField(
                textAlignVertical: TextAlignVertical.center,
                enabled: true,
                style: TextStyles.font14Regular(context: navigationContext),
                cursorColor: ColorManager.appMainColor(
                  context: navigationContext,
                ),
                keyboardType: TextInputType.text,
                onChanged: (_) {
                  cubit.clearSearchResults();
                },
                controller: cubit.controller,
                autofocus: false,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  isCollapsed: true,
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
                  disabledBorder: SharedFieldComponents.disabledBorder(
                    context: navigationContext,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minHeight: AppConstants.formFieldsAndButtonsHeight,
                    maxHeight: AppConstants.formFieldsAndButtonsHeight,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: ColorManager.grey(context: navigationContext),
                    size: 16.r,
                  ),
                  labelText: 'Search Places...',
                  labelStyle: TextStyles.font14Regular(
                    context: navigationContext,
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Search places',
                    onPressed: () =>
                        cubit.searchHandle(text: cubit.controller.text),
                    icon: Icon(
                      Icons.search,
                      color: ColorManager.appMainColor(
                        context: navigationContext,
                      ),
                    ),
                  ),
                ),
                onFieldSubmitted: (value) => cubit.searchHandle(text: value),
              ),
              SizedBox(height: 8.h),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: 8.w, bottom: 4.h),
                  child: Text(
                    'Search data © OpenStreetMap contributors',
                    style: TextStyles.font12Regular(context: navigationContext)
                        .copyWith(
                          color: ColorManager.grey(context: navigationContext),
                        ),
                  ),
                ),
              ),
              BlocSelector<
                SearchLocationCubit,
                SearchLocationStates,
                SearchedPlacesModel
              >(
                selector: (SearchLocationStates state) => SearchedPlacesModel(
                  loadingSearchList: state.loadingSearchList,
                  searchedPlaces: state.searchedPlaces,
                  resultText: state.resultText,
                ),
                builder:
                    (
                      BuildContext searchedPlacesBuilderContext,
                      SearchedPlacesModel searchedPlacesModel,
                    ) {
                      return Expanded(
                        child: searchedPlacesModel.loadingSearchList
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Platform.isIOS
                                      ? CupertinoActivityIndicator()
                                      : CircularProgressIndicator(),
                                ],
                              )
                            : ConditionalBuilder(
                                condition: searchedPlacesModel
                                    .searchedPlaces
                                    .isNotEmpty,
                                builder: (_) => ListView.separated(
                                  itemBuilder: (_, int index) {
                                    return Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          cubit.goToSearchedPlace(
                                            searchedPlace: searchedPlacesModel
                                                .searchedPlaces[index],
                                          );
                                        },
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Expanded(
                                              child: SizedBox(
                                                height: 40.h,
                                                child: IfTextBigThenSlide(
                                                  text: searchedPlacesModel
                                                      .searchedPlaces[index]
                                                      .displayName,
                                                  textStyle: TextStyles.font21Bold(
                                                    context:
                                                        searchedPlacesBuilderContext,
                                                  ),
                                                  ifTextIsNotBig:
                                                      TextPositionIfNotSliding
                                                          .center,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              Icons.location_on_sharp,
                                              color: ColorManager.themeReverseColor(
                                                context:
                                                    searchedPlacesBuilderContext,
                                              ),
                                              size: 28.r,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  separatorBuilder: (_, __) => Container(
                                    height: 1.h,
                                    width: double.infinity,
                                    color: ColorManager.grey(
                                      context: searchedPlacesBuilderContext,
                                    ),
                                  ),
                                  itemCount:
                                      searchedPlacesModel.searchedPlaces.length,
                                ),
                                fallback: (_) => Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      searchedPlacesModel.resultText,
                                      textAlign: TextAlign.center,
                                      style:
                                          TextStyles.font24Regular(
                                            context:
                                                searchedPlacesBuilderContext,
                                          ).copyWith(
                                            color: ColorManager.grey(
                                              context:
                                                  searchedPlacesBuilderContext,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                      );
                    },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
