import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hci_proj/pages/homescreen.dart';
import 'package:hci_proj/services/firestore.dart';

class LessonShower extends StatefulWidget {
  const LessonShower({Key? key, required this.lessonID, required this.userId});
  final String lessonID;
  final String userId;

  @override
  State<LessonShower> createState() => _LessonShowerState();
}

class _LessonShowerState extends State<LessonShower> {
  final FirestoreService firestoreService = FirestoreService();
  late Stream<DocumentSnapshot> _lessonStream;
  late Stream<DocumentSnapshot> _userStream;
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  String? _selectedAnswer;
  bool _answeredCorrectly = false;
  String? docID;
  int? heartCounter;
  String? level;
  String? lessonLevel;

  @override
  void initState() {
    super.initState();
    _lessonStream = FirebaseFirestore.instance
        .collection('Lessons')
        .doc(widget.lessonID)
        .snapshots();
    _userStream = FirebaseFirestore.instance
        .collection('Users')
        .doc(widget.userId)
        .snapshots();

    _loadQuestions();
    docID = widget.userId;
  }

  void _loadQuestions() async {
    final questionsSnap = await FirebaseFirestore.instance
        .collection('Lessons')
        .doc(widget.lessonID)
        .collection('Questions')
        .get();

    setState(() {
      _questions = questionsSnap.docs.map((doc) => doc.data()).toList();
    });
  }

  void _checkAnswer(String selectedAnswer) {
    setState(() {
      _selectedAnswer = selectedAnswer;

      final correctAnswerIndex =
          int.tryParse(_questions[_currentQuestionIndex]['CorrectAnswer']);

      if (correctAnswerIndex != null &&
          correctAnswerIndex >= 0 &&
          correctAnswerIndex <
              _questions[_currentQuestionIndex]['Choices'].length) {
        _answeredCorrectly = selectedAnswer ==
            _questions[_currentQuestionIndex]['Choices'][correctAnswerIndex];
      } else {
        // Handle invalid correct answer index
        _answeredCorrectly = false;
      }
    });
  }

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Congratulations!'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _nextQuestion() {
    if (_selectedAnswer != null) {
      setState(() {
        if (_answeredCorrectly) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              elevation: 0,
              backgroundColor: Colors.greenAccent,
              content: Container(
                height: MediaQuery.of(context).size.height * .15,
                width: MediaQuery.of(context).size.width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 15, 0, 0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.thumb_up,
                            size: 40, // Set the size of the icon
                            color: Colors.white, // Set the color of the icon
                          ),
                          SizedBox(width: 30),
                          Text(
                            'Correct',
                            style: TextStyle(
                              fontSize: 20, // Set the font size of the text
                              fontWeight: FontWeight.w900,
                              color:
                                  Colors.black87, // Set the color of the text
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 20),
                    // Add some space between the row and the button
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue, // Set the background color
                          borderRadius: BorderRadius.circular(
                              8), // Optional: Set border radius
                        ),
                        padding: EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 10), // Optional: Add padding
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SnackBarAction(
                                label: 'Next',
                                onPressed: () {
                                  // Action to perform when "Next" button is clicked
                                  if (_currentQuestionIndex <
                                      _questions.length - 1) {
                                    setState(() {
                                      _currentQuestionIndex++;
                                    });
                                  } else {
                                    int currentLevel =
                                        int.tryParse(level!) ?? 0;
                                    int lessonLevelInt =
                                        int.tryParse(lessonLevel!) ?? 0;
                                    if (currentLevel == lessonLevelInt) {
                                      currentLevel++;
                                      String newLevel = currentLevel.toString();
                                      firestoreService.updateLevel(
                                          docID!, newLevel);
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        elevation: 0,
                                        backgroundColor: Colors.greenAccent,
                                        content: Container(
                                          height: MediaQuery.of(context)
                                              .size
                                              .height,
                                          width:
                                              MediaQuery.of(context).size.width,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 10, 0, 0),
                                                child: Image.asset(
                                                  'assets/thumbsup.png',
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      .9,
                                                  fit: BoxFit.fill,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        0, 20, 0, 0),
                                                child: Row(
                                                  children: [
                                                    SizedBox(width: 40),
                                                    Column(
                                                      children: [
                                                        Text(
                                                          'Congratulations',
                                                          style: TextStyle(
                                                            fontSize:
                                                                24, // Set the font size of the text
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            color: Colors
                                                                .black87, // Set the color of the text
                                                          ),
                                                        ),
                                                        SizedBox(width: 40),
                                                        Text(
                                                          'Lesson Complete',
                                                          style: TextStyle(
                                                            fontSize:
                                                                24, // Set the font size of the text
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            color: Colors
                                                                .black87, // Set the color of the text
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                  height:
                                                      20), // Add some space between the row and the button
                                              Align(
                                                alignment: Alignment.center,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            MyHomePage(
                                                          docID: docID!,
                                                        ),
                                                      ),
                                                    );
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .removeCurrentSnackBar();
                                                  },
                                                  child: Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            .85,
                                                    height:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .height *
                                                            .08,
                                                    decoration: BoxDecoration(
                                                      color: Colors
                                                          .blue, // Set the background color
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8), // Optional: Set border radius
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      vertical: 10,
                                                      horizontal: 20,
                                                    ), // Optional: Add padding
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          'Go to Home',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 24),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        duration: Duration(seconds: 100),
                                      ),
                                    );
                                  }
                                },
                                textColor: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              duration: Duration(seconds: 20),
            ),
          );
        } else {
          print(lessonLevel);
          print('wrong answer');
          heartCounter = heartCounter! - 1;
          print(heartCounter);
          print(docID);
          firestoreService.removeHeart(docID!, heartCounter!);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              elevation: 0,
              backgroundColor: Colors.red,
              content: Container(
                height: MediaQuery.of(context).size.height * .15,
                width: MediaQuery.of(context).size.width,
                child: Row(
                  children: [
                    Icon(
                      Icons.thumb_down,
                      size: 40, // Set the size of the icon
                      color: Colors.white, // Set the color of the icon
                    ),
                    SizedBox(width: 40),
                    Text(
                      'Wrong answer. Try again.',
                      style: TextStyle(
                        fontSize: 20, // Set the font size of the text
                        fontWeight: FontWeight.w900,
                        color: Colors.black87, // Set the color of the text
                      ),
                    ),
                  ],
                ),
              ),
              duration: Duration(seconds: 2),
            ),
          );
          if (heartCounter! <= 0) {
            int seconds = 100;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                elevation: 0,
                backgroundColor: Colors.amberAccent,
                content: Container(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 0, 0),
                        child: Image.asset(
                          'assets/heart.png',
                          width: MediaQuery.of(context).size.width * .9,
                          fit: BoxFit.fill,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.report_problem,
                              size: 40, // Set the size of the icon
                              color: Colors.red, // Set the color of the icon
                            ),
                            SizedBox(width: 40),
                            Text(
                              'No more hearts :(',
                              style: TextStyle(
                                fontSize: 20, // Set the font size of the text
                                fontWeight: FontWeight.w900,
                                color:
                                    Colors.black87, // Set the color of the text
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                          height:
                              20), // Add some space between the row and the button
                      Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MyHomePage(
                                  docID: docID!,
                                ),
                              ),
                            );
                            ScaffoldMessenger.of(context)
                                .removeCurrentSnackBar();
                          },
                          child: Container(
                            width: MediaQuery.of(context).size.width * .85,
                            height: MediaQuery.of(context).size.height * .08,
                            decoration: BoxDecoration(
                              color: Colors.blue, // Set the background color
                              borderRadius: BorderRadius.circular(
                                  8), // Optional: Set border radius
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 20,
                            ), // Optional: Add padding
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Go to Home',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 24),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                duration: Duration(seconds: 100),
              ),
            );
          }

          _selectedAnswer = null;

          return;
        }

        _selectedAnswer = null;
        _answeredCorrectly = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.blueAccent,
          content: Container(
            height: MediaQuery.of(context).size.height * .15,
            width: MediaQuery.of(context).size.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 30, 0, 0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.question_mark,
                        size: 40, // Set the size of the icon
                        color: Colors.white, // Set the color of the icon
                      ),
                      SizedBox(
                          width:
                              10), // Adjust the spacing between the icon and text
                      Expanded(
                        child: Text(
                          'Please select an answer before confirming',
                          style: TextStyle(
                            fontSize: 20, // Set the font size of the text
                            fontWeight: FontWeight.w900,
                            color: Colors.black87, // Set the color of the text
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.0), // Adjustable height
        child: AppBar(
          title: StreamBuilder<DocumentSnapshot>(
            stream: _lessonStream,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final lessonData =
                    snapshot.data!.data() as Map<String, dynamic>;
                final lessonTitle = lessonData['LessonTitle'];
                lessonLevel = lessonData['Level'];

                if (snapshot.hasData && snapshot.data != null) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                    child: Text(
                      lessonTitle,
                      style: TextStyle(fontSize: 20),
                    ),
                  );
                } else {
                  return Text('error');
                }
              }
              // Add a default return statement
              return SizedBox(); // You can return any Widget here or use SizedBox as a placeholder
            },
          ),
          leading: Padding(
            padding: const EdgeInsets.fromLTRB(
                20, 20, 0, 0), // Same padding as other elements
            child: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyHomePage(
                      docID: docID!,
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 20, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    color: Colors.red,
                    icon: Icon(Icons.favorite),
                    onPressed: () {
                      // Handle heart icon press
                    },
                  ),
                  StreamBuilder<DocumentSnapshot>(
                    stream: _userStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data != null) {
                        var userData = snapshot.data!;
                        var hearts = userData['hearts'] ?? 0;
                        heartCounter = hearts;
                        level = userData['level'] ?? 0;
                        return Text(
                          'x $hearts',
                          style: TextStyle(fontSize: 20),
                        );
                      } else {
                        return Text('error');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
          backgroundColor: Colors.lightBlueAccent, // Green accent color
          elevation: 0, // No elevation
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _lessonStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final lessonData = snapshot.data!.data() as Map<String, dynamic>;
            final lessonTitle = lessonData['LessonTitle'];
            final lessonContent = lessonData['LessonContent'];

            if (_questions.isEmpty) {
              return Center(
                child: CircularProgressIndicator(),
              );
            }

            // Ensure _currentQuestionIndex is within the bounds of _questions list
            if (_currentQuestionIndex >= _questions.length) {
              return Center(
                child: Text('All questions have been completed.'),
              );
            }

            return _buildQuestionColumn();
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildChoiceButton(String choice) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: InkWell(
        onTap: () => _checkAnswer(choice),
        child: Container(
          width: 150, // Adjust the width as needed
          height: 150, // Adjust the height as needed
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: _selectedAnswer == choice ? Colors.green : Colors.red,
            border: Border.all(
              color:
                  _selectedAnswer == choice ? Colors.green : Colors.transparent,
              width: 10, // Adjust the border width as needed
            ),
          ),
          child: Image.network(
            choice, // Assuming 'choice' is a URL to the image
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceButtonRow(List<String> choices) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: choices.map((choice) => _buildChoiceButton(choice)).toList(),
    );
  }

  Widget _buildChoiceButtonGrid(List<dynamic> choices) {
    List<Widget> rows = [];
    for (int i = 0; i < choices.length; i += 2) {
      int endIndex = i + 2 < choices.length ? i + 2 : choices.length;
      rows.add(
          _buildChoiceButtonRow(choices.sublist(i, endIndex).cast<String>()));
    }
    return Column(children: rows);
  }

  Widget _buildChoiceButtonGrid1(List<dynamic> choices) {
    return GridView.count(
      crossAxisCount: 2, // 2 images per row
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(), // Prevent scrolling
      children: choices.map((choice) => _buildChoiceButton(choice)).toList(),
    );
  }

  Widget _buildQuestionColumn() {
    // Calculate the gradient colors based on the current question index
    double first = ((_currentQuestionIndex + 1) / _questions.length);
    double stop = ((_currentQuestionIndex + 2) / _questions.length);

    return Container(
      color: Colors.amber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 20, 30, 0),
            child: Container(
              width: MediaQuery.of(context).size.width * .05,
              height: MediaQuery.of(context).size.height * .02,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                  colors: [
                    Colors.green,
                    Colors.blue,
                  ],
                  stops: [
                    first,
                    stop,
                  ],
                ),
                borderRadius: BorderRadius.circular(10), // Set border radius
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Question ${_currentQuestionIndex + 1}',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _questions[_currentQuestionIndex]['QuestionText'],
              style: TextStyle(fontSize: 18),
            ),
          ),
          Column(
            children: [
              SizedBox(
                  height: 20), // Add spacing between the question and choices
              _buildChoiceButtonGrid(_questions[_currentQuestionIndex]
                  ['Choices'] as List<dynamic>),
              SizedBox(
                  height:
                      150), // Add spacing between the choices and the button
              GestureDetector(
                onTap: _nextQuestion,
                child: Container(
                  width: MediaQuery.of(context).size.width * .8,
                  height: MediaQuery.of(context).size.width *
                      .15, // Set width to match parent
                  decoration: BoxDecoration(
                    color: Colors.blueAccent, // Set the background color
                    borderRadius:
                        BorderRadius.circular(8), // Optional: Set border radius
                  ),
                  padding: EdgeInsets.symmetric(
                      vertical: 16, horizontal: 24), // Optional: Add padding
                  child: Text(
                    'Confirm',
                    textAlign: TextAlign.center, // Center the text horizontally
                    style: TextStyle(
                      fontSize: 24, // Adjust text size as needed
                      color: Colors.white, // Set text color
                    ),
                  ),
                ),
              )
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
