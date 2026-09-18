import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds every answer collected across the questionnaire flow (career goal,
/// profession, …) so the summary screen can render them and "Edit" links
/// can jump back without losing anything already answered.
class QuestionnaireAnswers {
  const QuestionnaireAnswers({this.careerGoal, this.profession});

  final String? careerGoal;
  final String? profession;

  QuestionnaireAnswers copyWith({String? careerGoal, String? profession}) {
    return QuestionnaireAnswers(
      careerGoal: careerGoal ?? this.careerGoal,
      profession: profession ?? this.profession,
    );
  }
}

class QuestionnaireController extends StateNotifier<QuestionnaireAnswers> {
  QuestionnaireController() : super(const QuestionnaireAnswers());

  void setCareerGoal(String value) {
    state = state.copyWith(careerGoal: value);
  }

  void setProfession(String value) {
    state = state.copyWith(profession: value);
  }
}

final questionnaireControllerProvider =
    StateNotifierProvider<QuestionnaireController, QuestionnaireAnswers>(
  (ref) => QuestionnaireController(),
);
