import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/course_image_url.dart';
import '../../core/utils/number_format.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/shimmer_box.dart';
import '../checkout/checkout_screen.dart';
import '../home/models/course.dart';
import '../home/provider/catalog_provider.dart';
import 'course_preview_screen.dart';
import 'curriculum_screen.dart';
import 'data/course_showcase.dart';
import 'data/sample_course.dart';
import 'models/course_detail_content.dart';
import 'models/remote_course_detail.dart';
import 'provider/course_detail_provider.dart';
import 'widgets/design/course_bottom_bar.dart';
import 'widgets/design/course_calls.dart';
import 'widgets/design/course_features.dart';
import 'widgets/design/course_header.dart';
import 'widgets/design/course_intro.dart';
import 'widgets/design/course_projects.dart';
import 'widgets/design/course_roadmap.dart';
import 'widgets/design/course_support.dart';
import 'widgets/design/course_tabs.dart';
import 'widgets/design/section_parts.dart';

/// SkillsYard's WhatsApp number, from skillsyard.com, with India's code.
const _whatsAppNumber = '919873248878';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({
    super.key,
    required this.course,
    this.promoCode,
    this.promoDiscountPercent,
  });

  final Course course;

  /// Set when this screen was opened from a live promotional banner — the
  /// buy flow uses this code directly instead of asking for one.
  final String? promoCode;

  /// The campaign's discount %, taken off the price on the checkout page.
  final int? promoDiscountPercent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slug = course.slug;
    if (slug == null) {
      return _body(course, CourseDetailContent(course, remote: sampleCourseDetail));
    }

    return ref
        .watch(courseDetailProvider(slug))
        .when(
          data: (remote) {
            final merged = _mergeCourse(course, remote);
            return _body(merged, CourseDetailContent(merged, remote: remote));
          },
          loading: () =>
              const Scaffold(backgroundColor: AppColors.background, body: _CourseDetailSkeleton()),
          // Falls back to the fully-static content rather than an error screen —
          // the summary data we already have is enough to show something.
          error: (error, stackTrace) => _body(course, CourseDetailContent(course)),
        );
  }

  Widget _body(Course course, CourseDetailContent content) => _CourseDetailBody(
    course: course,
    content: content,
    promoCode: promoCode,
    promoDiscountPercent: promoDiscountPercent,
  );

  Course _mergeCourse(Course summary, RemoteCourseDetail remote) {
    return Course(
      title: remote.title,
      instructor: remote.instructorNames.isNotEmpty
          ? remote.instructorNames.first
          : summary.instructor,
      rating: summary.rating,
      reviewCount: summary.reviewCount,
      price: remote.priceAmount != null
          ? '₹${formatThousands(remote.priceAmount!)}.00'
          : summary.price,
      priceAmount: remote.priceAmount ?? summary.priceAmount,
      image: remote.coverImg.isNotEmpty ? resolveCourseImageUrl(remote.coverImg) : summary.image,
      bestseller: summary.bestseller,
      slug: summary.slug,
      id: remote.id,
    );
  }
}

class _CourseDetailSkeleton extends StatelessWidget {
  const _CourseDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Stack(
      children: [
        AppShimmer(
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ShimmerBox(
                width: double.infinity,
                height: s(CourseHeaderPhoto.height - 19),
                borderRadius: BorderRadius.zero,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(s(16), s(38), s(16), 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(width: s(300), height: s(24)),
                    SizedBox(height: s(12)),
                    ShimmerBox(width: double.infinity, height: s(60)),
                    SizedBox(height: s(16)),
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) SizedBox(width: s(17)),
                          Expanded(
                            child: ShimmerBox(
                              width: double.infinity,
                              height: s(95),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: s(38)),
                    ShimmerBox(width: double.infinity, height: s(32)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const CourseTopBar(),
      ],
    );
  }
}

class _CourseDetailBody extends ConsumerStatefulWidget {
  const _CourseDetailBody({
    required this.course,
    required this.content,
    this.promoCode,
    this.promoDiscountPercent,
  });

  final Course course;
  final CourseDetailContent content;
  final String? promoCode;
  final int? promoDiscountPercent;

  @override
  ConsumerState<_CourseDetailBody> createState() => _CourseDetailBodyState();
}

class _CourseDetailBodyState extends ConsumerState<_CourseDetailBody> {
  final _scroll = ScrollController();

  /// Whether the page has scrolled past its photo. Only the top bar and the
  /// status bar listen to it, so the page itself isn't rebuilt mid-scroll.
  final _pastPhoto = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      _pastPhoto.value = _scroll.offset > context.scale(CourseHeaderPhoto.height - 110);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _pastPhoto.dispose();
    super.dispose();
  }

  void _apply() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => CheckoutScreen(
        course: widget.course,
        promoCode: widget.promoCode,
        promoDiscountPercent: widget.promoDiscountPercent,
      ),
    ),
  );

  Future<void> _scheduleCall() async {
    final message = "Hi SkillsYard, I'd like to schedule a call about ${widget.course.title}.";
    final link = Uri.https('wa.me', '/$_whatsAppNumber', {'text': message});
    var opened = false;
    try {
      opened = await launchUrl(link, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // Told to the user below.
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Couldn't open WhatsApp. Please try again.")));
    }
  }

  void _share(BuildContext button) {
    final box = button.findRenderObject() as RenderBox?;
    SharePlus.instance.share(
      ShareParams(
        text: '${widget.course.title}\n${_websiteLink()}',
        subject: widget.course.title,
        // An iPad opens the share sheet from here.
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  /// The course's page on skillsyard.com, or the site itself until the
  /// catalog, which has the category for the address, has loaded.
  Uri _websiteLink() {
    final slug = widget.course.slug;
    final catalog = ref.read(catalogProvider).valueOrNull;
    final summary = catalog?.courses.where((c) => c.slug == slug).firstOrNull;
    final category = catalog?.categories.where((c) => c.id == summary?.categoryId).firstOrNull;
    return Uri.https('skillsyard.com', category == null ? '' : '/category/${category.slug}/$slug');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final course = widget.course;
    final content = widget.content;
    final remote = content.remote;
    final showcase = CourseShowcase.of(course.slug);
    final video = remote?.coverVideo ?? '';
    final milestones = remote?.milestones ?? const [];
    final tools = remote?.tools ?? const [];

    Widget gap(double height) => SizedBox(height: s(height));

    final top = [
      CourseIntro(title: course.title, description: content.description),
      gap(30),
      CourseTabs(skills: content.learningOutcomes, slug: course.slug),
      gap(28),
      const DashedDivider(),
      gap(36),
      if (showcase.projects.isNotEmpty) ...[CourseProjects(projects: showcase.projects), gap(38)],
      NextStepCard(onApply: _apply, onScheduleCall: _scheduleCall, months: remote?.duration ?? 0),
      gap(38),
      AdviserBanner(onScheduleCall: _scheduleCall),
      gap(28),
      const DashedDivider(),
      gap(36),
    ];
    final learning = [
      if (milestones.isNotEmpty) ...[
        CourseRoadmap(
          milestones: milestones,
          onOpen: (index) => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CurriculumScreen(content: content, openSection: index),
            ),
          ),
        ),
        gap(38),
      ],
      if (showcase.features.isNotEmpty) ...[
        CourseFeatures(features: showcase.features),
        gap(28),
        const DashedDivider(),
        gap(36),
      ],
      if (tools.isNotEmpty) ...[CourseTools(tools: tools), gap(38)],
      const PlacementSupport(),
      gap(38),
      const SupportPictures(),
      gap(22),
      const CertificationBanner(),
      gap(25),
    ];

    return ValueListenableBuilder(
      valueListenable: _pastPhoto,
      builder: (context, past, page) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: past ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
        child: page!,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  RepaintBoundary(
                    child: CourseHeaderPhoto(
                      rating: course.rating,
                      reviewCount: course.reviewCount,
                      onPlay: video.isEmpty
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CoursePreviewScreen(title: course.title, url: video),
                              ),
                            ),
                    ),
                  ),
                  gap(19),
                  ConstrainedBox(
                    // Keeps the page's proportions on a tablet.
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      // Each section is drawn once and then only moved. Without
                      // this every scrolled pixel redraws the whole page.
                      children: [
                        for (final part in [...top, ...learning])
                          part is SizedBox ? part : RepaintBoundary(child: part),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: RepaintBoundary(
                child: ValueListenableBuilder(
                  valueListenable: _pastPhoto,
                  builder: (bar, past, _) =>
                      CourseTopBar(courseId: course.id, onShare: () => _share(bar), solid: past),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: CourseBottomBar(onApply: _apply, onScheduleCall: _scheduleCall),
      ),
    );
  }
}
