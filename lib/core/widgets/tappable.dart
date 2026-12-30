import 'package:flutter/material.dart';

/// A tap area that screen readers announce as a button. Null [onTap] turns it off.
class Tappable extends StatelessWidget {
  const Tappable({super.key, required this.onTap, required this.child, this.label});

  final VoidCallback? onTap;
  final Widget child;

  /// Needed when [child] has no text of its own.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: child),
  );
}

/// Tells the user a feature has no screen yet.
void showComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
}
