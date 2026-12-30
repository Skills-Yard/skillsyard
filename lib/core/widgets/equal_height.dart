import 'package:flutter/material.dart';

/// An [IntrinsicHeight] that measures its text again when a font has loaded.
///
/// Fonts are downloaded on the app's first run, so text is first laid out in a
/// stand-in font. Flutter then keeps the heights it measured with that font,
/// which would leave the cards inside too tall. [child] is built anew instead,
/// so it shouldn't hold state of its own.
class EqualHeight extends StatefulWidget {
  const EqualHeight({super.key, required this.child});

  final Widget child;

  @override
  State<EqualHeight> createState() => _EqualHeightState();
}

class _EqualHeightState extends State<EqualHeight> {
  int _fontLoads = 0;

  void _onFontLoaded() => setState(() => _fontLoads++);

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontLoaded);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontLoaded);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IntrinsicHeight(key: ValueKey(_fontLoads), child: widget.child);
}
