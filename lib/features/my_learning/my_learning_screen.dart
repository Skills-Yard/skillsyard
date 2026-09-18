import 'package:flutter/material.dart';

import '../../core/widgets/empty_state_browse_screen.dart';

class MyLearningScreen extends StatelessWidget {
  const MyLearningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateBrowseScreen(
      appBarTitle: 'My courses',
      headline: 'What will you learn first?',
      subtitle: 'Your courses will go here.',
    );
  }
}
