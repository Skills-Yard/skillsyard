import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/design_text.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/tappable.dart';
import '../my_learning/enrolled_course_screen.dart';
import '../my_learning/models/enrolled_course.dart';
import '../my_learning/provider/my_courses_provider.dart';
import '../wishlist/wishlist_screen.dart';
import 'account_screen.dart';
import 'profile_images.dart';

/// The Profile tab.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({
    super.key,
    this.userName = 'Aria Sharma',
    this.dayStreak = 4,
    this.onOpenLearning,
    this.onExplore,
  });

  /// The design's name and streak: the app doesn't store the user's name yet,
  /// and no API gives a streak.
  final String userName;
  final int dayStreak;

  final VoidCallback? onOpenLearning;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.scale;
    // Empty while loading, and for a user who isn't signed in.
    final courses = ref.watch(myCoursesProvider).valueOrNull ?? const <EnrolledCourse>[];
    final certificates = courses.where((c) => c.completionPercentage >= 100).length;
    final ongoing = courses.where((c) => c.completionPercentage < 100).firstOrNull;

    // The design leaves 44 px for the status bar; a taller one moves the page
    // down, over the extra sky the picture has for it.
    final shift = math.max(0.0, MediaQuery.paddingOf(context).top - s(44));

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: s(264) + shift,
                child: Image.asset(
                  ProfileImages.sky,
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: s(152) + shift,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(s(16))),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(16),
                      s(52) + shift,
                      s(16),
                      // The nav bar floats over the page; its height is in here.
                      MediaQuery.paddingOf(context).bottom + s(30),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TitleRow(
                          onBell: () => showComingSoon(context, 'Notifications'),
                          onSettings: () => open(const AccountScreen()),
                        ),
                        SizedBox(height: s(20)),
                        _UserCard(
                          name: userName,
                          courses: courses.length,
                          certificates: certificates,
                          streak: dayStreak,
                          onEdit: () => showComingSoon(context, 'Edit profile'),
                        ),
                        SizedBox(height: s(17)),
                        Row(
                          children: [
                            Expanded(
                              child: _ShortcutTile(
                                label: 'My Courses',
                                icon: ProfileImages.openBook,
                                iconWidth: 34,
                                iconHeight: 29.1,
                                colors: const [Color(0xFFBAD8FC), Color(0xFFD4E3FB)],
                                onTap: onOpenLearning,
                              ),
                            ),
                            SizedBox(width: s(17)),
                            Expanded(
                              child: _ShortcutTile(
                                label: 'Saved',
                                icon: ProfileImages.saved,
                                colors: const [Color(0xFFFDDECA), Color(0xFFFCEBE2)],
                                onTap: () => open(const WishlistScreen()),
                              ),
                            ),
                            SizedBox(width: s(17)),
                            Expanded(
                              child: _ShortcutTile(
                                label: 'Cart',
                                icon: ProfileImages.cart,
                                colors: const [Color(0xFFFFECA3), Color(0xFFFFF7CF)],
                                onTap: () => showComingSoon(context, 'Cart'),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: s(14)),
                        _ProBanner(onTap: () => showComingSoon(context, 'SkillsYard Pro')),
                        SizedBox(height: s(28)),
                        _OngoingCard(
                          enrolled: ongoing,
                          onTap: ongoing == null
                              ? onExplore
                              : () => open(EnrolledCourseScreen(enrolled: ongoing)),
                        ),
                        SizedBox(height: s(18)),
                        const _MenuCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Icon extends StatelessWidget {
  const _Icon(this.asset, this.width, [this.height]);

  final String asset;
  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: context.scale(width),
    height: context.scale(height ?? width),
    excludeFromSemantics: true,
  );
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.onBell, required this.onSettings});

  final VoidCallback onBell;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Row(
      children: [
        Expanded(
          child: Text(
            'My Profile',
            style: spartan(context, 24, FontWeight.w700, color: Colors.white),
          ),
        ),
        _RoundButton(icon: ProfileImages.bell, label: 'Notifications', onTap: onBell),
        SizedBox(width: s(12)),
        _RoundButton(icon: ProfileImages.settings, label: 'Settings', onTap: onSettings),
      ],
    );
  }
}

/// The icon files hold the white circle too, at 3..43 of their 48 px.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.label, required this.onTap});

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      label: label,
      child: Container(
        width: s(40),
        height: s(40),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: const Color(0x7D0045B3), blurRadius: s(4), offset: Offset(s(1), s(1))),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [Positioned(left: -s(3), top: -s(3), child: _Icon(icon, 48))],
        ),
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.name,
    required this.courses,
    required this.certificates,
    required this.streak,
    required this.onEdit,
  });

  final String name;
  final int courses;
  final int certificates;
  final int streak;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.all(s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(28)),
        image: const DecorationImage(
          image: AssetImage(ProfileImages.cardPattern),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(color: const Color(0x0F000000), blurRadius: s(8.9), offset: Offset(s(2), s(2))),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Tappable(onTap: onEdit, label: 'Change photo', child: const _Avatar()),
              SizedBox(width: s(12)),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: spartan(context, 18, FontWeight.w700),
                ),
              ),
              SizedBox(width: s(8)),
              Tappable(
                onTap: onEdit,
                child: Container(
                  height: s(22),
                  padding: EdgeInsets.symmetric(horizontal: s(9)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBF0D9),
                    borderRadius: BorderRadius.circular(s(200)),
                  ),
                  child: Row(
                    children: [
                      const _Icon(ProfileImages.pencil, 9),
                      SizedBox(width: s(4)),
                      Text('Edit Profile', style: spartan(context, 12, FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: s(14)),
          Row(
            children: [
              _Stat(
                icon: const _Icon(ProfileImages.courses, 15.1, 19.3),
                value: courses,
                color: DesignColors.green,
                label: 'Courses',
              ),
              _Stat(
                icon: const _Icon(ProfileImages.trophy, 24),
                value: certificates,
                color: const Color(0xFF6413C4),
                label: 'Certificates',
              ),
              _Stat(
                icon: const _Icon(ProfileImages.fire, 14.8, 19.7),
                value: streak,
                color: const Color(0xFFFD783A),
                label: 'Day Streak',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return SizedBox(
      width: s(64),
      height: s(61),
      child: Stack(
        children: [
          Container(
            width: s(60),
            height: s(60),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(image: AssetImage(ProfileImages.avatar), fit: BoxFit.cover),
            ),
            foregroundDecoration: const BoxDecoration(
              shape: BoxShape.circle,
              // The design's soft red inner shadow.
              gradient: RadialGradient(
                colors: [Color(0x0AFF0000), Color(0x14FF0000), Color(0x30FF0000)],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
          Positioned(
            left: s(40),
            top: s(37),
            child: Container(
              width: s(24),
              height: s(24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x2E000000),
                    blurRadius: s(4),
                    offset: Offset(0, -s(1)),
                  ),
                ],
              ),
              child: const _Icon(ProfileImages.pencil, 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.color, required this.label});

  final Widget icon;
  final int value;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: s(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  SizedBox(width: s(4)),
                  Text('$value', style: spartan(context, 20, FontWeight.w600, color: color)),
                ],
              ),
            ),
            SizedBox(height: s(4)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: spartan(context, 14, FontWeight.w500, color: DesignColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.label,
    required this.icon,
    required this.colors,
    required this.onTap,
    this.iconWidth = 41,
    this.iconHeight = 41,
  });

  final String label;
  final String icon;
  final List<Color> colors;
  final VoidCallback? onTap;
  final double iconWidth;
  final double iconHeight;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: s(95)),
        padding: EdgeInsets.only(top: s(18), bottom: s(8)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(s(14)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: spartan(context, 16, FontWeight.w500)),
            ),
            SizedBox(height: s(6)),
            SizedBox(
              height: s(41),
              child: Center(child: _Icon(icon, iconWidth, iconHeight)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The banner's words are part of its picture; the student stands out of it.
class _ProBanner extends StatelessWidget {
  const _ProBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      onTap: onTap,
      label:
          'SkillsYard Pro. Unlock premium courses, certifications and more benefits. Upgrade now',
      child: LayoutBuilder(
        builder: (context, box) {
          // Everything scales with the banner's own width, words included.
          final unit = box.maxWidth / 358;
          return SizedBox(
            height: 131 * unit,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14 * unit),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 116 * unit,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14 * unit),
                      child: Image.asset(
                        ProfileImages.proBanner,
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 220 * unit,
                    top: -2 * unit,
                    child: Image.asset(
                      ProfileImages.proGirl,
                      width: 148 * unit,
                      height: 141 * unit,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The course being learned now, or a way to find a first one.
class _OngoingCard extends StatelessWidget {
  const _OngoingCard({required this.enrolled, required this.onTap});

  final EnrolledCourse? enrolled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    final course = enrolled;
    final percent = (course?.completionPercentage ?? 0).clamp(0, 100).round();
    return Tappable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: s(121)),
        padding: EdgeInsets.fromLTRB(s(13), s(16), s(16), s(16)),
        decoration: BoxDecoration(
          color: const Color(0xFFF5FBF9),
          borderRadius: BorderRadius.circular(s(12)),
          border: Border.all(color: Colors.white, width: s(2)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x33116F46),
              blurRadius: s(8.5),
              offset: Offset(s(1), s(1)),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(
              ProfileImages.ongoing,
              width: s(75),
              height: s(55),
              excludeFromSemantics: true,
            ),
            SizedBox(width: s(15)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: s(22),
                    padding: EdgeInsets.symmetric(horizontal: s(9)),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(s(33)),
                      border: Border.all(color: DesignColors.ink),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _Icon(ProfileImages.play, 8.6, 9),
                        SizedBox(width: s(4)),
                        Text(
                          course == null ? 'Get started' : 'Ongoing',
                          style: spartan(context, 14, FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: s(8)),
                  Text(
                    course?.course.title ?? 'Start your first course',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: spartan(context, 20, FontWeight.w600),
                  ),
                  SizedBox(height: s(4)),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                course == null ? 'Pick what to learn' : '$percent% Completed',
                                style: spartan(context, 14, FontWeight.w500),
                              ),
                            ),
                            if (course != null) ...[
                              SizedBox(height: s(4)),
                              _ProgressBar(percent / 100),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: s(16)),
                      Container(
                        width: s(109),
                        height: s(32),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(s(200)),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFF4CD79A), Color(0xFF0D643E)],
                          ),
                        ),
                        child: Text(
                          course == null ? 'Explore' : 'Continue',
                          style: spartan(context, 16, FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar(this.value);

  final double value;

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      height: s(8),
      alignment: Alignment.centerLeft,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF494A4F),
        borderRadius: BorderRadius.circular(s(8)),
      ),
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s(8)),
            gradient: const LinearGradient(colors: [Color(0xFF106C44), Color(0xFF4BD598)]),
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard();

  static const _items = [
    ('Learning Stats', _Icon(ProfileImages.stats, 28)),
    ('My Certificates', _Icon(ProfileImages.certificates, 17.5, 18.3)),
    ('My Projects', _Icon(ProfileImages.projects, 20.5)),
    ('Help & Support', _Icon(ProfileImages.help, 21.5)),
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.scale;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s(25), vertical: s(8)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(s(12)),
        boxShadow: [BoxShadow(color: const Color(0x1F000000), blurRadius: s(9.5))],
      ),
      child: Column(
        children: [
          for (final (i, (label, icon)) in _items.indexed)
            Tappable(
              onTap: () => showComingSoon(context, label),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: s(8)),
                decoration: BoxDecoration(
                  border: i == _items.length - 1
                      ? null
                      : const Border(bottom: BorderSide(color: DesignColors.line)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: s(28),
                      height: s(28),
                      child: Center(child: icon),
                    ),
                    SizedBox(width: s(4)),
                    Expanded(child: Text(label, style: spartan(context, 16, FontWeight.w500))),
                    const _Icon(ProfileImages.chevron, 15),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
