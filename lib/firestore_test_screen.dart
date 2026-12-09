import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreTestScreen extends StatefulWidget {
  const FirestoreTestScreen({super.key});

  @override
  State<FirestoreTestScreen> createState() => _FirestoreTestScreenState();
}

class _FirestoreTestScreenState extends State<FirestoreTestScreen> {
  String message = 'Press the button to test Firestore.';
  bool loading = false;

  Future<void> testFirestore() async {
    setState(() {
      loading = true;
      message = 'Connecting to Firestore...';
    });

    try {
      final document = FirebaseFirestore.instance
          .collection('connection_tests')
          .doc('flutter_connection');

      // WRITE data to Firestore.
      await document.set({
        'app': 'PharmaBridge BD',
        'message': 'Flutter connected successfully!',
        'timestamp': FieldValue.serverTimestamp(),
      });

      // READ the same document.
      final result = await document.get(
        const GetOptions(source: Source.server),
      );

      if (!result.exists) {
        throw Exception('Document was not found.');
      }

      setState(() {
        message =
            'SUCCESS!\n\n'
            'Firebase Project: pharmabridge-bd\n'
            'Write: Successful\n'
            'Read: Successful\n\n'
            'Data received:\n${result.data()}';
      });
    } catch (e) {
      setState(() {
        message = 'CONNECTION FAILED:\n\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firestore Connection Test')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_done, size: 65, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                'PharmaBridge BD',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: loading ? null : testFirestore,
                child: Text(
                  loading ? 'Testing...' : 'Test Firebase Connection',
                ),
              ),
              const SizedBox(height: 24),
              SelectableText(message, textAlign: TextAlign.center),
              if (loading) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
