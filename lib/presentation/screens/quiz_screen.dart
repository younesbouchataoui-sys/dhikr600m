import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import '../bloc/quiz_cubit.dart';
import '../widgets/glass_card.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  late AnimationController _timerController;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
    
    // Auto-start quiz on load
    context.read<QuizCubit>().startQuiz();
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  void _onAnswerSelected(BuildContext context, int index) {
    context.read<QuizCubit>().submitAnswer(index);
    _timerController.stop();
  }

  void _showRewardModal(BuildContext context, int finalScore) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          contentPadding: EdgeInsets.zero,
          content: GlassCard(
            isOrnate: true,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.network(
                  'https://assets9.lottiefiles.com/packages/lf20_touohxv0.json',
                  width: 150,
                  height: 150,
                  repeat: true,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.emoji_events, size: 80, color: Colors.amber.shade400),
                ),
                const SizedBox(height: 16),
                const Text('أحسنت!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
                const SizedBox(height: 8),
                Text('نقاطك: $finalScore', style: const TextStyle(fontSize: 18, color: Colors.amber)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  child: const Text('العودة', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('الباحث عن المعنى'),
        centerTitle: true,
      ),
      body: BlocConsumer<QuizCubit, QuizState>(
        listener: (context, state) {
          if (state is QuizActive) {
            _timerController.reset();
            _timerController.forward();
          } else if (state is QuizCompleted) {
            _showRewardModal(context, state.finalScore);
          }
        },
        builder: (context, state) {
          if (state is QuizLoading || state is QuizInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is QuizActive) {
            return _buildActiveQuiz(context, theme, state.currentQuestion, state.questionIndex, state.score);
          }

          if (state is QuizAnswered) {
            return _buildAnsweredQuiz(context, theme, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildActiveQuiz(BuildContext context, ThemeData theme, dynamic currentQuestion, int index, int score) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('النقاط: $score', style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFFD4AF37))),
              Text('السؤال ${index + 1}', style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 80,
              height: 80,
              child: AnimatedBuilder(
                animation: _timerController,
                builder: (context, child) {
                  final progress = 1 - _timerController.value;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: theme.cardColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color.lerp(Colors.red, Colors.green, progress) ?? Colors.green,
                        ),
                      ),
                      Center(
                        child: Text(
                          '${(progress * 15).ceil()}',
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 32),
          GlassCard(
            isOrnate: true,
            padding: const EdgeInsets.all(24),
            child: Text(
              currentQuestion.questionText,
              style: theme.textTheme.headlineSmall?.copyWith(fontFamily: 'Amiri', height: 1.5, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: currentQuestion.options.length,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: InkWell(
                    onTap: () => _onAnswerSelected(context, i),
                    borderRadius: BorderRadius.circular(15),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        currentQuestion.options[i],
                        style: theme.textTheme.titleMedium?.copyWith(fontFamily: 'Uthmanic', fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnsweredQuiz(BuildContext context, ThemeData theme, dynamic state) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            isOrnate: true,
            padding: const EdgeInsets.all(24),
            child: Text(
              state.currentQuestion.questionText,
              style: theme.textTheme.headlineSmall?.copyWith(fontFamily: 'Amiri', height: 1.5, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: state.currentQuestion.options.length,
              itemBuilder: (context, i) {
                final bool isCorrectOption = i == state.currentQuestion.correctOptionIndex;
                final bool isSelectedOption = i == state.selectedOptionIndex;
                Color bgColor = Colors.transparent;
                if (isCorrectOption) {
                  bgColor = Colors.green.withValues(alpha: 0.3);
                } else if (isSelectedOption && !state.isCorrect) bgColor = Colors.red.withValues(alpha: 0.3);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: isCorrectOption ? Colors.green : (isSelectedOption && !state.isCorrect ? Colors.red : Colors.transparent), width: 2),
                    ),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        state.currentQuestion.options[i],
                        style: theme.textTheme.titleMedium?.copyWith(fontFamily: 'Uthmanic', fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (state.currentQuestion.explanation != null) ...[
            Text('توضيح: ${state.currentQuestion.explanation}', style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFFD4AF37))),
            const SizedBox(height: 16),
          ],
          ElevatedButton(
            onPressed: () => context.read<QuizCubit>().nextQuestion(),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('السؤال التالي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
