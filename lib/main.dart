import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MaterialApp(
    home: DictionaryHome(),
    debugShowCheckedModeBanner: false,
  ));
}

class DictionaryHome extends StatefulWidget {
  const DictionaryHome({super.key});

  @override
  State<DictionaryHome> createState() => _DictionaryHomeState();
}

class _DictionaryHomeState extends State<DictionaryHome> {
  final TextEditingController _controller = TextEditingController();
  String _definition = "Search for a word to see its meaning!";
  String _word = "Hello";
  String? _audioUrl;
  final AudioPlayer _player = AudioPlayer();
  

  @override
  void initState() {
    super.initState();
    _getRandomWord(); // This tells the app: "As soon as you start, get a random word!"
  }

// This function gets a random word 
  Future<void> _getRandomWord() async {
    final url = Uri.parse("https://random-word-api.herokuapp.com/word");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      String randomWord = data[0];
      // Now that we have a random word, we use our search function to find it!
      _searchWord(randomWord); 
    }
  }
  // This is the function that talks to the internet
 Future<void> _searchWord(String text) async {
  final url = Uri.parse("https://api.dictionaryapi.dev/api/v2/entries/en/$text");
  final response = await http.get(url);

  if (response.statusCode == 200) {
    // THIS IS THE LINE YOU ARE MISSING:
    final data = json.decode(response.body); 

    setState(() {
      // Now 'data' is defined, so these lines will work!
      _word = data[0]['word'];
      _definition = data[0]['meanings'][0]['definitions'][0]['definition'];

      var phonetics = data[0]['phonetics'] as List;
      if (phonetics.isNotEmpty) {
        _audioUrl = phonetics.firstWhere(
          (p) => p['audio'] != null && p['audio'] != "", 
          orElse: () => {'audio': null}
        )['audio'];
      }
    });
  } else {
    setState(() {
      _definition = "Word not found. Try again!";
    });
  }
}

Future<void> _playPronunciation() async {
    if (_audioUrl != null && _audioUrl!.isNotEmpty) {
      // If the URL doesn't start with http, we add it
      String url = _audioUrl!.startsWith('http') ? _audioUrl! : 'https:$_audioUrl';
      await _player.play(UrlSource(url));
    } else {
      // Show a message if no audio exists for that word
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No audio available for this word")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 6, 4, 146),
      appBar: AppBar(title: const Text("DEFINIX")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // --- THE SEARCH BOX ---
            TextField(
              controller: _controller,
              style: const TextStyle(color: Color.fromARGB(255, 15, 15, 15)),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color.fromARGB(255, 247, 246, 246),
                hintText: "Enter word",
                hintStyle: const TextStyle(color: Color.fromARGB(255, 61, 60, 60)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Color.fromARGB(255, 58, 56, 56)),
                  onPressed: () => _searchWord(_controller.text),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onSubmitted: (value) => _searchWord(value),
            ),
            
            const SizedBox(height: 30),

            // --- THE RESULT CARD ---

Container(
  width: double.infinity,
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: const Color.fromARGB(255, 247, 245, 245),
    borderRadius: BorderRadius.circular(15),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // 1. THIS ROW PUTS THE WORD AND BUTTON SIDE-BY-SIDE
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Word: $_word", 
            style: const TextStyle(color: Color.fromARGB(255, 13, 13, 13), fontSize: 22, fontWeight: FontWeight.bold)
          ),
          
          // 2. THIS IS YOUR MISSING ICON BUTTON
          IconButton(
            icon: const Icon(Icons.volume_up, color: Color.fromARGB(255, 13, 3, 154)),
            onPressed: () {
              // This calls the audio function we made earlier
              _playPronunciation(); 
            },
          ),
        ],
      ),
      
      const SizedBox(height: 10),
      
      // 3. THE DEFINITION TEXT
      Text(
        _definition, 
        style: const TextStyle(color: Color.fromARGB(255, 85, 84, 84), fontSize: 16)
      ),
    ],
  ),
),
          ],
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _controller.dispose(); // Cleans up the text box
    _player.dispose();     // Cleans up the audio player
    super.dispose();
  }
}