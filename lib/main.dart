import 'package:flutter/material.dart';

void main() => runApp(const QuizApp());

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const QuizScreen(),
    );
  }
}

enum QuestionType { trueFalse, multipleChoice, multiSelect }

class Question {
  final String text;
  final QuestionType type;
  final List<String> options;
  final Set<int> correct;

  const Question({
    required this.text,
    required this.type,
    required this.options,
    required this.correct,
  });
}

const List<Question> questions = [
  Question(
    text: 'Flutter uses the Dart programming language.',
    type: QuestionType.trueFalse,
    options: ['True', 'False'],
    correct: {0},
  ),
  Question(
    text: 'Which widget arranges its children vertically?',
    type: QuestionType.multipleChoice,
    options: ['Row', 'Column', 'Stack', 'Container'],
    correct: {1},
  ),
  Question(
    text: 'A StatelessWidget can call setState().',
    type: QuestionType.trueFalse,
    options: ['True', 'False'],
    correct: {1},
  ),
  Question(
    text: 'Which method rebuilds the UI after data changes?',
    type: QuestionType.multipleChoice,
    options: ['initState()', 'dispose()', 'setState()', 'main()'],
    correct: {2},
  ),
  Question(
    text:
        'Which of these are layout widgets? (Select all that apply)',
    type: QuestionType.multiSelect,
    options: ['Row', 'Column', 'String', 'int'],
    correct: {0, 1},
  ),
];

// ------ Quiz screen ----------

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  Set<int> _selected = {};

  void _selectOne(int option) {
    setState(() => _selected = {option});
  }

  void _toggle(int option, bool checked) {
    setState(() {
      if (checked) {
        _selected.add(option);
      } else {
        _selected.remove(option);
      }
    });
  }

  void _next() {
    final correct = questions[_index].correct;
    final isRight =
        _selected.length == correct.length &&
        _selected.containsAll(correct);
    final isLast = _index == questions.length - 1;

    setState(() {
      if (isRight) _score++;
      if (!isLast) {
        _index++;
        _selected = {};
      }
    });

    if (isLast) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(score: _score, total: questions.length),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[_index];
    final isLast = _index == questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1} of ${questions.length}'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_index + 1) / questions.length,
              ),
              const SizedBox(height: 24),
              Text(
                question.text,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: _buildOptions(question),
                ),
              ),
              ElevatedButton(
                onPressed: _selected.isEmpty ? null : _next,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(isLast ? 'Submit' : 'Next'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(Question question) {
    switch (question.type) {
      case QuestionType.trueFalse:
        return _buildTrueFalse(question);
      case QuestionType.multipleChoice:
        return _buildMultipleChoice(question);
      case QuestionType.multiSelect:
        return _buildCheckboxes(question);
    }
  }

  Widget _buildTrueFalse(Question question) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (int i = 0; i < question.options.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: ElevatedButton(
                onPressed: () => _selectOne(i),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(100),
                  backgroundColor: _selected.contains(i)
                      ? colors.primary
                      : null,
                  foregroundColor: _selected.contains(i)
                      ? colors.onPrimary
                      : null,
                ),
                child: Text(
                  question.options[i],
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMultipleChoice(Question question) {
    return RadioGroup<int>(
      groupValue: _selected.firstOrNull,
      onChanged: (value) {
        if (value != null) _selectOne(value);
      },
      child: Column(
        children: [
          for (int i = 0; i < question.options.length; i++)
            Card(
              child: RadioListTile<int>(
                value: i,
                title: Text(question.options[i]),
                selected: _selected.contains(i),
                selectedTileColor: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCheckboxes(Question question) {
    return Column(
      children: [
        for (int i = 0; i < question.options.length; i++)
          Card(
            child: CheckboxListTile(
              value: _selected.contains(i),
              onChanged: (checked) => _toggle(i, checked ?? false),
              title: Text(question.options[i]),
              selected: _selected.contains(i),
              selectedTileColor: Theme.of(context)
                  .colorScheme
                  .primaryContainer,
            ),
          ),
      ],
    );
  }
}

// ---- Result screen ------

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
  });

  String _message(int percent) {
    if (percent == 100) return 'Perfect score! Outstanding work!';
    if (percent >= 80)
      return 'Great job! You really know your stuff.';
    if (percent >= 50)
      return 'Good effort! A little more practice will do it.';
    return "Don't give up! Review the lessons and try again.";
  }

  @override
  Widget build(BuildContext context) {
    final percent = (score / total * 100).round();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Result'), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 90,
                color: Colors.amber,
              ),
              const SizedBox(height: 16),
              Text(
                'Score: $score / $total',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text('$percent%', style: textTheme.displayMedium),
              const SizedBox(height: 16),
              Text(
                _message(percent),
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const QuizScreen(),
                    ),
                  );
                },
                child: const Text('Restart Quiz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
