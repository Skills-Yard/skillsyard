import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/design_text.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/shimmer_box.dart';
import '../../core/widgets/tappable.dart';
import '../account/profile_images.dart';
import '../compiler/compilers_screen.dart';
import '../course_detail/widgets/design/round_buttons.dart';
import '../course_detail/widgets/design/section_parts.dart';
import '../wishlist/wishlist_screen.dart';
import 'enrolled_course_screen.dart';
import 'learning_images.dart';
import 'models/enrolled_course.dart';
import 'models/learning_library.dart';
import 'provider/learning_library_provider.dart';
import 'provider/my_courses_provider.dart';
import 'widgets/library_tile.dart';
import 'widgets/ongoing_card.dart';

enum _Shelf { inProgress, completed, certificates }

/// The Learnings tab.
class MyLearningScreen extends ConsumerStatefulWidget {
  const MyLearningScreen({super.key, this.onExplore});

  /// Opens the Explore tab, where courses are searched for.
  final VoidCallback? onExplore;

  @override
  ConsumerState<MyLearningScreen> createState() => _MyLearningScreenState();
}

class _MyLearningScreenState extends ConsumerState<MyLearningScreen> {
  _Shelf _shelf = _Shelf.inProgress;

  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  void _openCourse(EnrolledCourse course) => _open(EnrolledCourseScreen(enrolled: course));

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final library = ref.watch(learningLibraryProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                _Header(onSaved: () => _open(const WishlistScreen()), onSearch: widget.onExplore),
                Expanded(
                  child: SingleChildScrollView(
                    // The nav bar floats over the page; its height is in here.
                    padding: EdgeInsets.only(
                      top: s(4),
                      bottom: MediaQuery.paddingOf(context).bottom + s(24),
                    ),
                    child: library.when(
                      data: _page,
                      loading: () => const _Skeleton(),
                      error: (error, stackTrace) =>
                          _LoadError(onRetry: () => ref.invalidate(myCoursesProvider)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(LearningLibrary library) {
    final s = context.scale;
    final current = library.current;
    Widget margins(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        margins(const _Heading('Continue Learning')),
        SizedBox(height: s(12)),
        margins(
          OngoingCard(
            enrolled: current,
            onTap: current == null ? widget.onExplore : () => _openCourse(current),
          ),
        ),
        SizedBox(height: s(28)),
        margins(const _Heading('My Course Library')),
        SizedBox(height: s(12)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: s(16)),
          child: Row(
            spacing: s(12),
            children: [
              for (final shelf in _Shelf.values)
                _ShelfChip(
                  label: switch (shelf) {
                    _Shelf.inProgress => 'In Progress (${library.inProgress.length})',
                    _Shelf.completed => 'Completed (${library.completed.length})',
                    _Shelf.certificates => 'Certificates',
                  },
                  selected: shelf == _shelf,
                  onTap: () => setState(() => _shelf = shelf),
                ),
            ],
          ),
        ),
        SizedBox(height: s(12)),
        margins(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: s(14),
            children: [
              ..._tiles(library),
              _CompilerRow(onTap: () => Navigator.of(context).push(CompilersScreen.route())),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _tiles(LearningLibrary library) {
    final certificates = _shelf == _Shelf.certificates;
    final courses = _shelf == _Shelf.inProgress ? library.inProgress : library.completed;
    if (courses.isEmpty) {
      return [
        _Note(switch (_shelf) {
          _Shelf.inProgress => 'Courses you are learning will be here.',
          _Shelf.completed => 'Courses you finish will be here.',
          _Shelf.certificates => 'Finish a course to earn its certificate.',
        }),
      ];
    }
    return [
      for (final course in courses)
        LibraryTile(
          enrolled: course,
          certificate: certificates,
          onTap: certificates
              ? () => showComingSoon(context, 'Your certificate')
              : () => _openCourse(course),
          trailing: certificates
              ? const DesignIcon(ProfileImages.chevron, width: 15)
              : const DesignIcon(LearningImages.play, width: 40),
        ),
    ];
  }
}

/// The title and search bar, which stay in place while the page scrolls.
class _Header extends StatelessWidget {
  const _Header({required this.onSaved, required this.onSearch});

  final VoidCallback onSaved;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final top = math.max(MediaQuery.paddingOf(context).top + s(4), s(52));
    return Padding(
      padding: EdgeInsets.fromLTRB(s(16), top, s(16), s(12)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('My Learning', style: spartan(context, 24, FontWeight.w700)),
                ),
              ),
              Tappable(onTap: onSaved, label: 'Saved courses', child: const BookmarkButton()),
            ],
          ),
          SizedBox(height: s(16)),
          Row(
            children: [
              Expanded(
                child: Tappable(
                  onTap: onSearch,
                  child: Container(
                    height: s(43),
                    padding: EdgeInsets.symmetric(horizontal: s(16)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(s(46)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x1A1B1C1C),
                          blurRadius: s(13),
                          offset: Offset(s(1), s(1)),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const DesignIcon(LearningImages.search, width: 20),
                        SizedBox(width: s(6)),
                        Expanded(
                          child: Text(
                            'Search for courses, programs...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: spartan(context, 18, FontWeight.w500, color: DesignColors.faint),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: s(12)),
              Tappable(
                onTap: onSearch,
                label: 'Filter courses',
                child: Container(
                  width: s(40),
                  height: s(40),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF23CF84), Color(0xFF126943)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x521B1C1C),
                        blurRadius: s(4.4),
                        offset: Offset(s(1), s(4)),
                      ),
                    ],
                  ),
                  child: const DesignIcon(LearningImages.filter, width: 20, height: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: spartan(context, 20, FontWeight.w700)));
}

class _ShelfChip extends StatelessWidget {
  const _ShelfChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Semantics(
      selected: selected,
      child: Tappable(
        onTap: onTap,
        child: Container(
          height: s(32),
          padding: EdgeInsets.symmetric(horizontal: s(20)),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? null : DesignColors.line,
            gradient: selected ? DesignColors.greenGradient : null,
            borderRadius: BorderRadius.circular(s(200)),
          ),
          child: Text(
            label,
            style: spartan(
              context,
              16,
              FontWeight.w500,
              color: selected ? Colors.white : DesignColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// The way to the online compilers, which nothing else in the app opens.
class _CompilerRow extends StatelessWidget {
  const _CompilerRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(s(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(s(8)),
          border: Border.all(color: DesignColors.line),
        ),
        child: Row(
          children: [
            Icon(Icons.code_rounded, size: s(24), color: DesignColors.darkGreen),
            SizedBox(width: s(12)),
            Expanded(child: Text('Online compilers', style: spartan(context, 16, FontWeight.w500))),
            const DesignIcon(ProfileImages.chevron, width: 15),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: context.scale(28)),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: spartan(context, 16, FontWeight.w500, color: DesignColors.muted, height: 1.2),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const _Note("Couldn't load your courses."),
      _ShelfChip(label: 'Try again', selected: true, onTap: onRetry),
    ],
  );
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    Widget box(double height, [double? width]) => ShimmerBox(
      width: width == null ? double.infinity : s(width),
      height: s(height),
      borderRadius: BorderRadius.circular(s(8)),
    );
    return AppShimmer(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: s(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(20, 160),
            SizedBox(height: s(12)),
            box(121),
            SizedBox(height: s(28)),
            box(20, 160),
            SizedBox(height: s(12)),
            box(32, 270),
            for (var i = 0; i < 3; i++) ...[SizedBox(height: s(i == 0 ? 12 : 14)), box(86)],
          ],
        ),
      ),
    );
  }
}
