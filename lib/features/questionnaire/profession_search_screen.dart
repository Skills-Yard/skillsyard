import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/responsive.dart';
import 'answers_summary_screen.dart';
import 'questionnaire_controller.dart';
import 'widgets/question_progress_bar.dart';

const List<String> _popularFields = [
  'Software Development',
  'Product Design',
  'Data Science',
  'Digital Marketing',
  'Finance',
  'Project Management',
  'Graphic Design',
  'Human Resources',
];

class ProfessionSearchScreen extends ConsumerStatefulWidget {
  const ProfessionSearchScreen({super.key});

  @override
  ConsumerState<ProfessionSearchScreen> createState() =>
      _ProfessionSearchScreenState();
}

class _ProfessionSearchScreenState extends ConsumerState<ProfessionSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<String> _results;

  @override
  void initState() {
    super.initState();
    _results = _popularFields;
    _searchController.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _results = query.isEmpty
          ? _popularFields
          : _popularFields
              .where((field) => field.toLowerCase().contains(query))
              .toList();
    });
  }

  void _selectProfession(String profession) {
    ref.read(questionnaireControllerProvider.notifier).setProfession(profession);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AnswersSummaryScreen()),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const BackButton()),
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const QuestionProgressBar(step: 2, totalSteps: 3),
              SizedBox(height: context.scale(28)),
              Text('What is your profession?', style: AppTextStyles.h1),
              SizedBox(height: context.scale(20)),
              TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search a field or profession',
                  prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
                ),
              ),
              SizedBox(height: context.scale(24)),
              Text('Popular fields', style: AppTextStyles.h3),
              SizedBox(height: context.scale(8)),
              Expanded(
                child: ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final field = _results[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(field, style: AppTextStyles.body),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: AppColors.textMuted,
                      ),
                      onTap: () => _selectProfession(field),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
