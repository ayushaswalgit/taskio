import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../goal/presentation/screens/goal_details_screen.dart';
import '../cubit/search_cubit.dart';
import '../cubit/search_state.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/search_empty_view.dart';
import '../widgets/search_result_tile.dart';

class SearchScreen extends StatefulWidget {
  final FocusNode? focusNode;
  const SearchScreen({super.key, this.focusNode});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<SearchCubit>().loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onClear() {
    _searchController.clear();
    context.read<SearchCubit>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                child: SearchBarWidget(
                  controller: _searchController,
                  focusNode: widget.focusNode,
                  onChanged: (val) {
                    context.read<SearchCubit>().onQueryChanged(val);
                    setState(() {});
                  },
                  onClear: _onClear,
                ),
              ),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, state) {
                    if (state.status == SearchStatus.loading &&
                        state.allGoals.isEmpty &&
                        state.allTasks.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.green),
                      );
                    }

                    if (state.status == SearchStatus.failure &&
                        state.allGoals.isEmpty &&
                        state.allTasks.isEmpty) {
                      return SearchEmptyView.error(
                        errorMessage: state.errorMessage,
                        onRetry: () => context.read<SearchCubit>().loadData(),
                      );
                    }

                    if (!state.isSearching) {
                      return const SearchEmptyView.initial();
                    }

                    if (!state.hasResults) {
                      return SearchEmptyView.noResults(query: state.query);
                    }

                    return ListView(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      children: [
                        if (state.filteredGoals.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Goals',
                            count: state.filteredGoals.length,
                          ),
                          SizedBox(height: 8.h),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.filteredGoals.length,
                            separatorBuilder: (_, __) => SizedBox(height: 8.h),
                            itemBuilder: (context, index) {
                              final goal = state.filteredGoals[index];
                              return SearchResultTile.goal(
                                goal: goal,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => GoalDetailsScreen(goal: goal),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          SizedBox(height: 20.h),
                        ],
                        if (state.filteredTasks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Tasks',
                            count: state.filteredTasks.length,
                          ),
                          SizedBox(height: 8.h),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: state.filteredTasks.length,
                            separatorBuilder: (_, __) => SizedBox(height: 8.h),
                            itemBuilder: (context, index) {
                              final task = state.filteredTasks[index];
                              return SearchResultTile.task(
                                task: task,
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Task: ${task.title}'),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTextStyles.h2.copyWith(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: 6.w),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          decoration: BoxDecoration(
            color: AppColors.greenSoft,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            '$count',
            style: AppTextStyles.muted.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.green,
            ),
          ),
        ),
      ],
    );
  }
}
