import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const ArtistDatabaseScreen(),
    );
  }
}

class ArtistDatabaseScreen extends StatefulWidget {
  const ArtistDatabaseScreen({super.key});

  @override
  State<ArtistDatabaseScreen> createState() => _ArtistDatabaseScreenState();
}

class _ArtistDatabaseScreenState extends State<ArtistDatabaseScreen> {
  // Reference to the Realtime Database
// REPLACE YOUR OLD _dbRef WITH THIS:
  final DatabaseReference _dbRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://containerwithdatabase-default-rtdb.asia-southeast1.firebasedatabase.app/',
  ).ref("Artists");

  // This list holds the controllers for every dynamic container
  final List<Map<String, TextEditingController>> _controllers = [];

  @override
  void initState() {
    super.initState();
    _addNewContainer(); // Add the first input set by default
  }

  // Function to add a new set of input fields
  void _addNewContainer() {
    setState(() {
      _controllers.add({
        "artist": TextEditingController(),
        "movie": TextEditingController(),
      });
    });
  }

  // Function to push all data to Firebase
  void _saveToDatabase() async {
    bool hasData = false;

    for (var entry in _controllers) {
      String artistName = entry["artist"]!.text;
      String movieName = entry["movie"]!.text;

      if (artistName.isNotEmpty && movieName.isNotEmpty) {
        hasData = true;
        // Push data to Firebase
        await _dbRef.push().set({
          "artistName": artistName,
          "movie": movieName,
          "timestamp": DateTime.now().toIso8601String(),
        });
      }
    }

    if (hasData) {
      // Show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data successfully saved to Firebase!")),
      );

      // THIS IS THE FIX: Clear the text boxes after saving
      setState(() {
        for (var entry in _controllers) {
          entry["artist"]!.clear(); // Wipes the Artist name box
          entry["movie"]!.clear();  // Wipes the Movie name box
        }
      });
    } else {
      // Show a warning if they clicked save with empty boxes
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in at least one artist and movie.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Artist & Movie Database"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _controllers.length, // Change .itemCount to .length
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.all(10),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        Text("Artist Entry #${index + 1}",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        TextField(
                          controller: _controllers[index]["artist"],
                          decoration: const InputDecoration(labelText: "Artist Name"),
                        ),
                        TextField(
                          controller: _controllers[index]["movie"],
                          decoration: const InputDecoration(labelText: "Movie Name"),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _addNewContainer,
                  icon: const Icon(Icons.add),
                  label: const Text("Add More"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent),
                ),
                ElevatedButton.icon(
                  onPressed: _saveToDatabase,
                  icon: const Icon(Icons.cloud_upload),
                  label: const Text("Save to Firebase"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}