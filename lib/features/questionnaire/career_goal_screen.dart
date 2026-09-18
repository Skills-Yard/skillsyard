import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'profession_search_screen.dart';
import 'questionnaire_controller.dart';
import 'widgets/question_option_tile.dart';
import 'widgets/question_progress_bar.dart';

const List<String> _careerGoalOptions = [
  'Land my first job',
  'Switch to a new career',
  'Grow in my current role',
  'Just exploring',
];

class CareerGoalScreen extends ConsumerStatefulWidget {
  const CareerGoalScreen({super.key});

  @override
  ConsumerState<CareerGoalScreen> createState() => _CareerGoalScreenState();
}

class _CareerGoalScreenState extends ConsumerState<CareerGoalScreen> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    _selected = ref.read(questionnaireControllerProvider).careerGoal;
  }

  void _next() {
    if (_selected == null) return;
    ref.read(questionnaireControllerProvider.notifier).setCareerGoal(_selected!);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProfessionSearchScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        actions: [
          TextButton(
            onPressed: _next,
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuestionProgressBar(step: 1, totalSteps: 3),
              SizedBox(height: context.scale(28)),
              Text('Learning for your career?', style: AppTextStyles.h1),
              SizedBox(height: context.scale(8)),
              Text(
                'Pick the option that best describes your goal.',
                style: AppTextStyles.bodyMuted,
              ),
              SizedBox(height: context.scale(28)),
              Expanded(
                child: ListView.separated(
                  itemCount: _careerGoalOptions.length,
                  separatorBuilder: (_, _) => SizedBox(height: context.scale(12)),
                  itemBuilder: (context, index) {
                    final option = _careerGoalOptions[index];
                    return QuestionOptionTile(
                      label: option,
                      selected: _selected == option,
                      onTap: () => setState(() => _selected = option),
                    );
                  },
                ),
              ),
              SizedBox(height: context.scale(16)),
              ElevatedButton(
                onPressed: _selected == null ? null : _next,
                child: const Text('Next'),
              ),
              SizedBox(height: context.scale(16)),
            ],
          ),
        ),
      ),
    );
  }
}
