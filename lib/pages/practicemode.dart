import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hci_proj/pages/homescreen.dart';
import 'package:hci_proj/pages/lesson_shower_screen.dart';
import 'package:hci_proj/pages/practiceLesson.dart';
import 'package:hci_proj/pages/welcome_screen.dart';

class PracticePage extends StatefulWidget {
  const PracticePage({Key? key, required this.docID});
  final String docID;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late Stream<DocumentSnapshot> _userStream;
  var heartCount;
  String? docIdxd;

  @override
  void initState() {
    super.initState();
    _userStream = FirebaseFirestore.instance
        .collection('Users')
        .doc(widget.docID)
        .snapshots();
    String? userID = widget.docID;
  }

  void _confirmLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Logout'),
          content: Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text('No'),
            ),
            ElevatedButton(
              onPressed: () {
                // Add logic to logout
                // For example: _logout();

                Navigator.of(context).pop(); // Close dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => WelcomeScreen()),
                );
              },
              child: Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.0), // Adjustable height
        child: AppBar(
          title: Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
            child: Text('Practice Mode'),
          ),
          centerTitle: true, // Center the title
          leading: Builder(
            // This Builder is used to access the Scaffold's context to open the drawer
            builder: (context) => Padding(
              padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
              child: IconButton(
                // Drawer icon on the left
                icon: Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 20, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    color: Colors.blue,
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
                        heartCount = hearts;
                        return Text(
                          '∞',
                          style: TextStyle(fontSize: 26),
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
          backgroundColor: Colors.greenAccent, // Green accent color
          elevation: 0, // No elevation
        ),
      ),
      drawer: Drawer(
        // Drawer widget containing your settings
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/logo.png', // Replace 'your_image.png' with your image asset path
                      fit: BoxFit.contain,
                    ),
                  ),
                  Text(
                    'SignQuest', // You can remove this text if not needed
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
              decoration: BoxDecoration(
                color: Colors.blue,
              ),
            ),
            ListTile(
              title: Text('Learn Mode'),
              onTap: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (context) => MyHomePage(
                            docID: docIdxd!,
                          )),
                );
              },
            ),
            ListTile(
              title: Text('Logout'),
              onTap: () {
                _confirmLogoutDialog(context);
              },
            ),
            // Add more ListTile widgets for additional drawer items
          ],
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _userStream,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            var userData = snapshot.data!;
            var username = userData['username'];
            var userId = userData.id;
            docIdxd = userId;
            var hearts = userData['hearts'] ?? 0;
            var userLevel = int.tryParse(userData['level'].toString()) ??
                0; // Convert to integer, default to 0 if not valid

            return Container(
              color: Colors.lightBlueAccent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 10),
                    child: Center(
                      child: Text(
                        'Welcome, $username',
                        style: TextStyle(
                            fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SizedBox(
                      height:
                          20), // Add some space between welcome message and lesson containers
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('Lessons')
                        .orderBy('Level', descending: false)
                        .snapshots(),
                    builder: (context, lessonSnapshot) {
                      if (lessonSnapshot.hasData) {
                        var lessons = lessonSnapshot.data!.docs;
                        return Column(
                          children: lessons.map((lessonDoc) {
                            var lessonTitle = lessonDoc['LessonTitle'];
                            var lessonLevel = int.tryParse(
                                    lessonDoc['Level'].toString()) ??
                                0; // Convert to integer, default to 0 if not valid
                            bool isClickable = userLevel >= lessonLevel;
                            String lessonDocId = lessonDoc.id;
                            return GestureDetector(
                              onTap: isClickable
                                  ? () {
                                      // Handle container tap
                                      // You can navigate to another screen or perform other actions here
                                      if (hearts == 0) {
                                        print('No hearts');
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            elevation: 0,
                                            backgroundColor: Colors.amberAccent,
                                            content: Container(
                                              height: MediaQuery.of(context)
                                                  .size
                                                  .height,
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .fromLTRB(0, 10, 0, 0),
                                                    child: Image.asset(
                                                      'assets/heart.png',
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              .9,
                                                      fit: BoxFit.fill,
                                                    ),
                                                  ),
                                                  const Padding(
                                                    padding: const EdgeInsets
                                                        .fromLTRB(0, 20, 0, 0),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.report_problem,
                                                          size:
                                                              40, // Set the size of the icon
                                                          color: Colors
                                                              .red, // Set the color of the icon
                                                        ),
                                                        SizedBox(width: 40),
                                                        Column(
                                                          children: [
                                                            Text(
                                                              'No more hearts ',
                                                              style: TextStyle(
                                                                fontSize:
                                                                    20, // Set the font size of the text
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w900,
                                                                color: Colors
                                                                    .black87, // Set the color of the text
                                                              ),
                                                            ),
                                                            SizedBox(width: 40),
                                                            Text(
                                                              'Practice past lessons',
                                                              style: TextStyle(
                                                                fontSize:
                                                                    20, // Set the font size of the text
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w900,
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
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .removeCurrentSnackBar();
                                                      },
                                                      child: Container(
                                                        width: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .width *
                                                            .85,
                                                        height: MediaQuery.of(
                                                                    context)
                                                                .size
                                                                .height *
                                                            .08,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors
                                                              .blue, // Set the background color
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                  8), // Optional: Set border radius
                                                        ),
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                          vertical: 10,
                                                          horizontal: 20,
                                                        ), // Optional: Add padding
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Text(
                                                              'Go back',
                                                              style: TextStyle(
                                                                  color: Colors
                                                                      .white,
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
                                      } else {
                                        print(lessonDocId);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                PracticeLessonShower(
                                              lessonID: lessonDocId,
                                              userId: userId,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  : null, // Disable tap if lesson level is higher than user level
                              child: Container(
                                width: MediaQuery.of(context).size.width * .8,
                                margin: EdgeInsets.symmetric(vertical: 10),
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: isClickable
                                      ? Colors.deepOrange
                                      : Colors
                                          .grey, // Change color based on clickability
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  lessonTitle,
                                  style: TextStyle(
                                    color: isClickable
                                        ? Colors.white
                                        : Colors.grey[
                                            400], // Change text color based on clickability
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      } else {
                        return Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          } else {
            return Center(
              child: Text('Loading...'),
            );
          }
        },
      ),
    );
  }
}
