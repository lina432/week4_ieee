# Interactive Quiz App

Week 4, Task 4: Flutter Basics – State & Interactive UI

A Flutter app that shows one question at a time, keeps score and displays a result screen at the end.

## Demo

[▶ Watch the demo video](assets/week4.mp4)


https://github.com/user-attachments/assets/6ed53fdd-13b3-436b-894c-379463699440



## Features

- True / False questions with two large buttons
- Multiple choice questions with `RadioListTile`
- A "select all that apply" question with `CheckboxListTile`
- Highlighting of the selected answer
- **Next** / **Submit** button that stays disabled until an answer is selected
- Progress bar and question counter
- Result screen with total score, percentage and a motivational message
- Restart button

## Requirements

- Flutter 3.35 or newer (needed for `RadioGroup`)

## How to Run

```bash
git clone https://github.com/lina432/week4_ieee.git
cd week4_ieee
flutter pub get
flutter run
```

## Code Structure

All code is in `lib/main.dart`.

| Class | Type | Role |
|---|---|---|
| `QuizApp` | `StatelessWidget` | App theme and first screen |
| `Question` | Data class | Question text, type, options and correct answers |
| `QuizScreen` | `StatefulWidget` | Shows questions, handles selection and score |
| `ResultScreen` | `StatelessWidget` | Shows score, percentage and message |

## How It Works

1. `_index` holds the current question number.
2. Choosing an answer updates `_selected` inside `setState`, which redraws the screen.
3. Pressing **Next** compares `_selected` with the correct answers and adds 1 to `_score` if they match.
4. After the last question, `Navigator.pushReplacement` opens the result screen.

## Result Messages

| Percentage | Message |
|---|---|
| 100% | Perfect score! Outstanding work! |
| 80–99% | Great job! You really know your stuff. |
| 50–79% | Good effort! A little more practice will do it. |
| Below 50% | Don't give up! Review the lessons and try again. |

## Adding Questions

Add a `Question` to the `questions` list. `correct` holds the positions of the right options, starting from 0.

```dart
Question(
  text: 'Which widget overlaps its children?',
  type: QuestionType.multipleChoice,
  options: ['Row', 'Column', 'Stack'],
  correct: {2},
),
```
