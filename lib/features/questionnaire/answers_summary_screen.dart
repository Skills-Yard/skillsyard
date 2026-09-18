import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import '../home/main_shell.dart';
import 'career_goal_screen.dart';
import 'profession_search_screen.dart';
import 'questionnaire_controller.dart';

class AnswersSummaryScreen extends ConsumerWidget {
  const AnswersSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(questionnaireControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Your answers', style: AppTextStyles.h1),
              SizedBox(height: context.scale(8)),
              Text(
                'Review what you told us — you can edit any answer.',
                style: AppTextStyles.bodyMuted,
              ),
              SizedBox(height: context.scale(24)),
              Expanded(
                child: ListView(
                  children: [
                    _AnswerRow(
                      label: 'Career goal',
                      value: answers.careerGoal ?? 'Not answered',
                      onEdit: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CareerGoalScreen()),
                      ),
                    ),
                    const Divider(color: AppColors.divider, height: 1),
                    _AnswerRow(
                      label: 'Profession',
                      value: answers.profession ?? 'Not answered',
                      onEdit: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfessionSearchScreen(),
                        ),
                      ),
                    ),
                    const Divider(color: AppColors.divider, height: 1),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (route) => false,
                  );
                },
                child: const Text('Get recommendations'),
              ),
              SizedBox(height: context.scale(16)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.scale(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyText3),
                SizedBox(height: context.scale(4)),
                Text(value, style: AppTextStyles.h3),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('Edit')),
        ],
      ),
    );
  }
}
