import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  final String title;
  final String content;

  Lesson({required this.title, required this.content});
}

class Question {
  final String questionText;
  final String correctAnswer;
  final List<String> choices;

  Question(
      {required this.questionText,
      required this.correctAnswer,
      required this.choices});
}

class LessonDataPage extends StatelessWidget {
  final CollectionReference lessonsCollection =
      FirebaseFirestore.instance.collection('Lessons');

  // Function to add lesson data to Firestore
  Future<void> addLessonData() async {
    // Lesson data
    Lesson lesson1 = Lesson(
      title: "Introduction to Flutter",
      content: "This lesson covers the basics of Flutter development.",
    );

    Lesson lesson2 = Lesson(
      title: "Advanced Flutter Topics",
      content: "This lesson covers advanced topics in Flutter development.",
    );

    // Question data for Lesson 1
    Question question1Lesson1 = Question(
      questionText: "What is Flutter?",
      correctAnswer: "A",
      choices: [
        "A. A framework for building mobile apps",
        "B. A programming language",
        "C. A database"
      ],
    );

    // Question data for Lesson 2
    Question question1Lesson2 = Question(
      questionText: "What is a Stateful Widget?",
      correctAnswer: "B",
      choices: [
        "A. A widget with no state",
        "B. A widget with mutable state",
        "C. A widget with global state"
      ],
    );

    // Add lesson data to Firestore
    await lessonsCollection.add({
      'LessonTitle': lesson1.title,
      'LessonContent': lesson1.content,
    }).then((lesson1DocRef) {
      // Add question data for Lesson 1
      lesson1DocRef.collection('Questions').add({
        'QuestionText': question1Lesson1.questionText,
        'CorrectAnswer': question1Lesson1.correctAnswer,
        'Choices': question1Lesson1.choices,
      });
    });

    await lessonsCollection.add({
      'LessonTitle': lesson2.title,
      'LessonContent': lesson2.content,
    }).then((lesson2DocRef) {
      // Add question data for Lesson 2
      lesson2DocRef.collection('Questions').add({
        'QuestionText': question1Lesson2.questionText,
        'CorrectAnswer': question1Lesson2.correctAnswer,
        'Choices': question1Lesson2.choices,
      });
    });

    print('Lesson data added to Firestore');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Lesson Data to Firestore'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            addLessonData();
          },
          child: Text('Add Lesson Data to Firestore'),
        ),
      ),
    );
  }
}
