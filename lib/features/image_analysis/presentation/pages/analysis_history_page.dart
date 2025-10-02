import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_history_card.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/history_search_bar.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/history_filter_chips.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/history_statistics_header.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

class AnalysisHistoryPage extends StatefulWidget {
  const AnalysisHistoryPage({super.key});

  @override
  State<AnalysisHistoryPage> createState() => _AnalysisHistoryPageState();
}

class _AnalysisHistoryPageState extends State<AnalysisHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String? _selectedPeriod;
  ChartAnalysisType? _selectedType;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<AnalysisHistoryBloc>().add(const LoadAnalysisHistoryEvent());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom && _hasMoreItems) {
      final state = context.read<AnalysisHistoryBloc>().state;
      if (state is AnalysisHistoryLoaded) {
        context.read<AnalysisHistoryBloc>().add(
              LoadAnalysisHistoryEvent(
                page: state.currentPage + 1,
                title: _searchController.text.isNotEmpty
                    ? _searchController.text
                    : null,
                dateFrom: _dateFrom?.toIso8601String(),
                dateTo: _dateTo?.toIso8601String(),
                type: _selectedType?.value,
              ),
            );
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  bool get _hasMoreItems {
    final state = context.read<AnalysisHistoryBloc>().state;
    return state is AnalysisHistoryLoaded && !state.hasReachedMax;
  }

  void _performSearch(String query) {
    context.read<AnalysisHistoryBloc>().add(
          LoadAnalysisHistoryEvent(
            title: query.isNotEmpty ? query : null,
            dateFrom: _dateFrom?.toIso8601String(),
            dateTo: _dateTo?.toIso8601String(),
            type: _selectedType?.value,
            refresh: true,
          ),
        );
  }

  void _applyFilters({
    String? period,
    ChartAnalysisType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) {
    setState(() {
      _selectedPeriod = period;
      _selectedType = type;
      _dateFrom = dateFrom;
      _dateTo = dateTo;
    });

    context.read<AnalysisHistoryBloc>().add(
          LoadAnalysisHistoryEvent(
            title: _searchController.text.isNotEmpty
                ? _searchController.text
                : null,
            dateFrom: _dateFrom?.toIso8601String(),
            dateTo: _dateTo?.toIso8601String(),
            type: _selectedType?.value,
            refresh: true,
          ),
        );
  }

  void _deleteAnalysis(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Delete Analysis',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this analysis? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => NavigatorService.goBack(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              NavigatorService.goBack();
              context.read<AnalysisHistoryBloc>().add(DeleteAnalysisEvent(id));
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => NavigatorService.goBack(),
                    ),
                    const Text(
                      'Analysis History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: BlocConsumer<AnalysisHistoryBloc, AnalysisHistoryState>(
                  listener: (context, state) {
                    if (state is AnalysisHistoryError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(state.message),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else if (state is AnalysisDeletedSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Analysis deleted successfully'),
                          backgroundColor: AppColors.accent,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    if (state is AnalysisHistoryLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      );
                    }

                    if (state is AnalysisHistoryError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 80,
                              color: Colors.red,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading history',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.message,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                context.read<AnalysisHistoryBloc>().add(
                                      const LoadAnalysisHistoryEvent(
                                          refresh: true),
                                    );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.primary,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is AnalysisHistoryLoaded ||
                        state is AnalysisHistoryRefreshing) {
                      final analyses = state is AnalysisHistoryLoaded
                          ? state.analyses
                          : (state as AnalysisHistoryRefreshing)
                              .currentAnalyses;

                      if (analyses.isEmpty) {
                        return Column(
                          children: [
                            // Search and filters even when empty
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Column(
                                children: [
                                  HistorySearchBar(
                                    controller: _searchController,
                                    onSearch: _performSearch,
                                  ),
                                  const SizedBox(height: 16),
                                  HistoryFilterChips(
                                    selectedPeriod: _selectedPeriod,
                                    selectedType: _selectedType,
                                    onFiltersChanged: _applyFilters,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                            Expanded(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.history_outlined,
                                      size: 80,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No Analysis Found',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Create your first chart analysis to see it here',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      return RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.primary,
                        onRefresh: () async {
                          context.read<AnalysisHistoryBloc>().add(
                                const RefreshAnalysisHistoryEvent(),
                              );
                        },
                        child: CustomScrollView(
                          controller: _scrollController,
                          slivers: [
                            // Statistics Header
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child:
                                    HistoryStatisticsHeader(analyses: analyses),
                              ),
                            ),

                            // Search Bar
                            // SliverToBoxAdapter(
                            //   child: Padding(
                            //     padding: const EdgeInsets.all(16.0),
                            //     child: HistorySearchBar(
                            //       controller: _searchController,
                            //       onSearch: _performSearch,
                            //     ),
                            //   ),
                            // ),

                            // Filter Chips
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: HistoryFilterChips(
                                  selectedPeriod: _selectedPeriod,
                                  selectedType: _selectedType,
                                  onFiltersChanged: _applyFilters,
                                ),
                              ),
                            ),

                            const SliverToBoxAdapter(
                                child: SizedBox(height: 16)),

                            // Analysis List
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  if (index >= analyses.length) {
                                    return _hasMoreItems
                                        ? const Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                color: AppColors.accent,
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink();
                                  }

                                  final analysis = analyses[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                      vertical: 8.0,
                                    ),
                                    child: AnalysisHistoryCard(
                                      analysis: analysis,
                                      onTap: () {
                                        // Navigate to analysis details
                                        Navigator.pushNamed(
                                          context,
                                          '/analysis_result',
                                          arguments: analysis,
                                        );
                                      },
                                      onDelete: () =>
                                          _deleteAnalysis(analysis.id!),
                                    ),
                                  );
                                },
                                childCount:
                                    analyses.length + (_hasMoreItems ? 1 : 0),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return const SizedBox.shrink();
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
