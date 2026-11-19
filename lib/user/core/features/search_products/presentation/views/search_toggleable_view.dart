import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/widgets/cancel_button.dart';
import 'package:shopping/user/core/features/search_products/presentation/views/widgets/search_bar_text_form_field.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

enum SearchResultsLayout { masonryGrid, verticalList }

/// واجهة بحث عامة: تستقبل الحالة والنتائج وطريقة عرضها، من غير ما تنفذ البحث.
class SearchProductBuilder<T> extends StatelessWidget {
  final VoidCallback onCancelPressed;
  final bool isSearchState;
  final Widget child;
  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;
  final String query;
  final String hintText;
  final String emptyHintText;
  final String notFoundHintText;
  final List<T> results;
  final Widget Function(BuildContext context, T result) itemBuilder;
  final SearchResultsLayout resultsLayout;
  final bool isLoading;
  final String? failureMessage;
  final VoidCallback? onRetry;
  final ScrollController? resultsScrollController;

  const SearchProductBuilder({
    super.key,
    required this.onCancelPressed,
    required this.isSearchState,
    required this.child,
    required this.controller,
    required this.onQueryChanged,
    required this.query,
    required this.hintText,
    required this.emptyHintText,
    required this.notFoundHintText,
    required this.results,
    required this.itemBuilder,
    required this.resultsLayout,
    this.isLoading = false,
    this.failureMessage,
    this.onRetry,
    this.resultsScrollController,
  });

  Widget _transitionBuilder(Widget child, Animation<double> animation) {
    final isSearch = child.key == const ValueKey('search');
    final slideAnimation = Tween<Offset>(
      begin: Offset(0, isSearch ? 0.1 : -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(position: slideAnimation, child: child),
    );
  }

  void _cancelSearch(BuildContext context) {
    controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    onQueryChanged('');
    onCancelPressed();
  }

  Widget _buildSearchResults(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (failureMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failureMessage!,
              style: TextStyles.font14Regular(context: context),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null)
              GestureDetector(
                onTap: onRetry,
                child: Icon(
                  Icons.refresh,
                  size: 20.r,
                  color: ColorManager.themeReverseColor(context: context),
                ),
              ),
          ],
        ),
      );
    }

    final message = query.trim().isEmpty
        ? emptyHintText
        : results.isEmpty
        ? notFoundHintText
        : null;

    if (message != null) {
      return SizedBox(
        height: MediaQuery.sizeOf(context).height - 250.h,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyles.font24Regular(
                context: context,
              ).copyWith(color: ColorManager.grey(context: context)),
            ),
          ],
        ),
      );
    }

    return switch (resultsLayout) {
      SearchResultsLayout.masonryGrid => SingleChildScrollView(
        child: Column(
          children: [
            MasonryGridView.count(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              crossAxisCount: 2,
              mainAxisSpacing: 8.r,
              crossAxisSpacing: 11.w,
              itemBuilder: (context, index) =>
                  itemBuilder(context, results[index]),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: results.length,
            ),
          ],
        ),
      ),
      SearchResultsLayout.verticalList => ListView.builder(
        controller: resultsScrollController,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        itemCount: results.length,
        itemBuilder: (context, index) => itemBuilder(context, results[index]),
      ),
    };
  }

  Widget _buildSearchView(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.r),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SearchBarTextFormField(
                  controller: controller,
                  onChanged: onQueryChanged,
                  hintText: hintText,
                ),
              ),
              CancelButton(onCancelPressed: () => _cancelSearch(context)),
            ],
          ),
          SizedBox(height: 8.h),
          Expanded(child: _buildSearchResults(context)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: _transitionBuilder,
      child: isSearchState
          ? KeyedSubtree(
              key: const ValueKey('search'),
              child: _buildSearchView(context),
            )
          : KeyedSubtree(key: const ValueKey('content'), child: child),
    );
  }
}
