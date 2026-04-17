import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: WellNexHome()),
  );
}

class WellNexHome extends StatefulWidget {
  const WellNexHome({super.key});

  @override
  State<WellNexHome> createState() => _WellNexHomeState();
}

class _WellNexHomeState extends State<WellNexHome> {
  final TextEditingController _inputController = TextEditingController();
  String _responseMessage = "Result will appear here...";
  bool _isLoading = false;

  // ⚠️ ACTION: Change '192.168.1.XX' to your computer's IP (e.g., 192.168.1.15)
  final String _myIP = "localhost";

  Future<void> sendToAI() async {
    if (_inputController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _responseMessage = "Asking WellNex AI...";
    });

    try {
      // This calls your Python backend
      final url = Uri.parse(
        "http://$_myIP:8000/search_remedy?symptom=${_inputController.text}",
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() => _responseMessage = response.body);
      } else {
        setState(
          () => _responseMessage = "Server Error: ${response.statusCode}",
        );
      }
    } catch (e) {
      setState(
        () => _responseMessage =
            "Connection Error! \n1. Is Python running? \n2. Is the IP correct? \n3. Is Firewall off?",
      );
      print("Error details: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "WellNex Wellness Companion",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.teal[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Icon(Icons.eco, size: 80, color: Colors.teal),
              const SizedBox(height: 20),
              TextField(
                controller: _inputController,
                decoration: InputDecoration(
                  labelText: "How are you feeling?",
                  hintText: "e.g. I have a sore throat",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : sendToAI,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal[800],
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Get Natural Remedy",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.teal),
                ),
                child: Text(
                  _responseMessage,
                  style: const TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
