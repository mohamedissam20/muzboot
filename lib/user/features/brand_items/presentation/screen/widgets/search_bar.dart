import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_cubit.dart';
import 'package:shopping/user/features/brand_items/presentation/controller/brand_items_states.dart';

class SearchBar extends StatelessWidget {
  const SearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    final BrandItemsCubit cubit = context.read<BrandItemsCubit>();
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 8.r, end: 8.r, top: 8.r),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  textAlignVertical: TextAlignVertical.center,
                  enabled: true,
                  style: TextStyles.font14Regular(context: context),
                  cursorColor: ColorManager.appMainColor(context: context),
                  keyboardType: TextInputType.text,
                  onChanged: (value) {
                    cubit.searchHandle(text: value.trim());
                  },
                  onTap: () {
                    cubit.searchState();
                  },
                  controller: cubit.controller,
                  autofocus: false,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    isCollapsed: true,
                    fillColor: SharedFieldComponents.formFieldFillColor(
                      isEnabled: true,
                      context: context,
                    ),
                    enabledBorder: SharedFieldComponents.enableBorder(
                      context: context,
                      isValidField: true,
                    ),
                    focusedBorder: SharedFieldComponents.focusedBorder(
                      context: context,
                      isValidField: true,
                    ),
                    border: SharedFieldComponents.border(),
                    disabledBorder: SharedFieldComponents.disabledBorder(
                      context: context,
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minHeight: AppConstants.formFieldsAndButtonsHeight,
                      maxHeight: AppConstants.formFieldsAndButtonsHeight,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: ColorManager.grey(context: context),
                      size: 16.r,
                    ),
                    labelText: 'Search items...',
                    labelStyle: TextStyles.font14Regular(context: context),
                  ),
                ),
              ),
              BlocSelector<BrandItemsCubit, BrandItemsStates, bool>(
                selector: (BrandItemsStates state) => state.isSearchState,
                builder: (BuildContext context, bool isSearchState) {
                  if (!isSearchState) return const SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.all(8.0.r),
                    child: GestureDetector(
                      onTap: () {
                        cubit.cancelSearchState();
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyles.font15Regular(context: context),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const IfSearchStateSizedBox(),
        ],
      ),
    );
  }
}


class IfSearchStateSizedBox extends StatelessWidget {
  const IfSearchStateSizedBox({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrandItemsCubit, BrandItemsStates>(
      buildWhen: (previous, BrandItemsStates current) =>
          previous.isSearchState != current.isSearchState,
      builder: (BuildContext context, BrandItemsStates state) {
        if (state.isSearchState) {
          return SizedBox(height: 8.h);
        }
        return const SizedBox.shrink();
      },
    );
  }
}