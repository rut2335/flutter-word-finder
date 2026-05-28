import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'מילון אנגלי-אנגלי',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const DictionaryHomePage(),
    );
  }
}

class DictionaryHomePage extends StatefulWidget {
  const DictionaryHomePage({Key? key}) : super(key: key);

  @override
  _DictionaryHomePageState createState() => _DictionaryHomePageState();
}

class _DictionaryHomePageState extends State<DictionaryHomePage> {
  final TextEditingController _controller = TextEditingController();
  String _word = "";
  String _definition = "";
  String _partOfSpeech = "";
  bool _isLoading = false;
  String _errorMessage = "";

  // פונקציה שמבצעת את הקריאה ל-API מתוך הקובץ שהגדרת
  Future<void> fetchWordDefinition(String word) async {
    if (word.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = "";
      _definition = "";
      _partOfSpeech = "";
    });

    // ה-API שנבחר מתוך רשימת ה-APIs שבקובץ
    final String apiUrl =
        "https://api.dictionaryapi.dev/api/v2/entries/en/$word";

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          // חילוץ הנתונים מתוך המבנה של ה-JSON שהתקבל
          final meanings = data[0]['meanings'];
          if (meanings != null && meanings.isNotEmpty) {
            setState(() {
              _word = data[0]['word'] ?? word;
              _partOfSpeech = meanings[0]['partOfSpeech'] ?? '';
              _definition = meanings[0]['definitions'][0]['definition'] ??
                  'לא נמצא פירוש';
            });
          }
        }
      } else {
        setState(() {
          _errorMessage = "המילה לא נמצאה במילון.";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "שגיאה בחיבור לרשת. נסה שוב.";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('אפליקציית מילון'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // שדה קלט להקלדת המילה באנגלית
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'הקלד מילה באנגלית',
                hintText: 'לדוגמה: hello, flutter, computer',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    fetchWordDefinition(_controller.text.trim());
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (value) {
                fetchWordDefinition(value.trim());
              },
            ),
            const SizedBox(height: 20),

            // הצגת אינדיקטור טעינה במידה והנתונים בדרך
            if (_isLoading)
              const CircularProgressIndicator()
            else if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              )
            else if (_definition.isNotEmpty)
              // הצגת הנתונים שהתקבלו מה-API על המסך
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _word.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_partOfSpeech.isNotEmpty)
                        Text(
                          'Part of Speech: $_partOfSpeech',
                          style: const TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      const Divider(height: 20),
                      const Text(
                        'Definition:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _definition,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
