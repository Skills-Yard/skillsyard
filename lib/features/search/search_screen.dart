import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/data/browse_categories.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/category_list.dart';
import '../../core/widgets/course_tile_skeleton.dart';
import '../course_detail/widgets/course_list_tile.dart';
import '../home/models/course.dart';
import 'data/search_api.dart';
import 'models/search_course_result.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<SearchCourseResult>? _results;
  bool _isSearching = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = null;
        _error = null;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(trimmed));
  }

  Future<void> _search(String query) async {
    setState(() {
      _isSearching = true;
      _error = null;
    });
    try {
      final results = await SearchApi.searchCourses(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _isSearching = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isSearching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not search right now. Please try again.';
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            children: [
              SizedBox(height: context.scale(12)),
              TextField(
                controller: _searchController,
                onChanged: _onQueryChanged,
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
                ),
              ),
              SizedBox(height: context.scale(20)),
              Expanded(
                child: hasQuery ? _buildResults(context) : _buildDefaultContent(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    if (_isSearching) {
      return AppShimmer(
        child: ListView(
          children: [
            for (int i = 0; i < 5; i++) ...[
              const CourseTileSkeleton(),
              SizedBox(height: context.scale(20)),
            ],
          ],
        ),
      );
    }
    if (_error != null) {
      return Center(child: Text(_error!, style: AppTextStyles.bodyMuted));
    }
    final results = _results;
    if (results == null) {
      return const SizedBox.shrink();
    }
    if (results.isEmpty) {
      return Center(
        child: Text('No courses found.', style: AppTextStyles.bodyMuted),
      );
    }
    return ListView(
      children: [
        for (final result in results) ...[
          CourseListTile(course: Course.fromSearchResult(result), showPriceAndBadge: true),
          SizedBox(height: context.scale(20)),
        ],
      ],
    );
  }

  Widget _buildDefaultContent(BuildContext context) {
    return ListView(
      children: [
        Text('Top searches', style: AppTextStyles.h2),
        SizedBox(height: context.scale(14)),
        Wrap(
          spacing: context.scale(10),
          runSpacing: context.scale(10),
          children: [
            for (final term in topSearches)
              GestureDetector(
                onTap: () {
                  _searchController.text = term;
                  _onQueryChanged(term);
                  setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.scale(14),
                    vertical: context.scale(8),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(term, style: AppTextStyles.bodyText1),
                ),
              ),
          ],
        ),
        SizedBox(height: context.scale(28)),
        Text('Browse categories', style: AppTextStyles.h2),
        const CategoryList(showChevron: true),
        SizedBox(height: context.scale(24)),
      ],
    );
  }
}
