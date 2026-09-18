import 'package:flutter/material.dart';

import '../../core/widgets/empty_state_browse_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateBrowseScreen(
      appBarTitle: 'Wishlist',
      headline: 'Want to save something for later?',
      subtitle: 'Your wishlist will go here.',
    );
  }
}
