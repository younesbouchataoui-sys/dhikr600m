import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/quiz_model.dart';
import 'package:equatable/equatable.dart';
import 'dart:math';

abstract class QuizState extends Equatable {
  const QuizState();
  
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizActive extends QuizState {
  final QuizQuestion currentQuestion;
  final int score;
  final int questionIndex;
  
  const QuizActive({
    required this.currentQuestion,
    required this.score,
    required this.questionIndex,
  });

  @override
  List<Object?> get props => [currentQuestion, score, questionIndex];
}

class QuizAnswered extends QuizState {
  final QuizQuestion currentQuestion;
  final int selectedOptionIndex;
  final bool isCorrect;
  final int score;
  final int questionIndex;

  const QuizAnswered({
    required this.currentQuestion,
    required this.selectedOptionIndex,
    required this.isCorrect,
    required this.score,
    required this.questionIndex,
  });

  @override
  List<Object?> get props => [currentQuestion, selectedOptionIndex, isCorrect, score, questionIndex];
}

class QuizCompleted extends QuizState {
  final int finalScore;
  final int totalQuestions;
  
  const QuizCompleted({
    required this.finalScore,
    required this.totalQuestions,
  });

  @override
  List<Object?> get props => [finalScore, totalQuestions];
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit() : super(QuizInitial());

  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int _score = 0;

  void startQuiz() {
    emit(QuizLoading());
    // For "Meaning Seeker" challenge
    _questions = [
      QuizQuestion(
        id: '1',
        type: QuizType.meaningSeeker,
        questionText: 'أي آية تدل على أن الله أرسل محمداً رحمة للعالمين؟',
        options: [
          'وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِلْعَالَمِينَ',
          'قُلْ يَا أَيُّهَا النَّاسُ إِنِّي رَسُولُ اللَّهِ إِلَيْكُمْ جَمِيعًا',
          'مُحَمَّدٌ رَسُولُ اللَّهِ',
        ],
        correctOptionIndex: 0,
        explanation: 'سورة الأنبياء، آية 107',
      ),
      QuizQuestion(
        id: '2',
        type: QuizType.meaningSeeker,
        questionText: 'ما الآية التي تدل على أن مع العسر يسراً؟',
        options: [
          'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
          'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
          'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
        ],
        correctOptionIndex: 0,
        explanation: 'سورة الشرح، آية 5',
      ),
      QuizQuestion(
        id: '3',
        type: QuizType.meaningSeeker,
        questionText: 'آية تأمر بغض البصر؟',
        options: [
          'قُلْ لِلْمُؤْمِنِينَ يَغُضُّوا مِنْ أَبْصَارِهِمْ',
          'وَأَقِيمُوا الصَّلَاةَ وَآتُوا الزَّكَاةَ',
          'يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ',
        ],
        correctOptionIndex: 0,
        explanation: 'سورة النور، آية 30',
      )
    ];
    _questions.shuffle(Random());
    
    _currentIndex = 0;
    _score = 0;
    
    emit(QuizActive(
      currentQuestion: _questions[_currentIndex],
      score: _score,
      questionIndex: _currentIndex,
    ));
  }

  void submitAnswer(int selectedIndex) {
    if (state is! QuizActive) return;
    
    final currentQ = _questions[_currentIndex];
    final isCorrect = selectedIndex == currentQ.correctOptionIndex;
    
    if (isCorrect) {
      _score += 10;
    }

    emit(QuizAnswered(
      currentQuestion: currentQ,
      selectedOptionIndex: selectedIndex,
      isCorrect: isCorrect,
      score: _score,
      questionIndex: _currentIndex,
    ));
  }

  void nextQuestion() {
    _currentIndex++;
    if (_currentIndex < _questions.length) {
      emit(QuizActive(
        currentQuestion: _questions[_currentIndex],
        score: _score,
        questionIndex: _currentIndex,
      ));
    } else {
      emit(QuizCompleted(
        finalScore: _score,
        totalQuestions: _questions.length,
      ));
    }
  }
}
