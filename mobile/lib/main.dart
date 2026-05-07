import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';

const String _apiBaseUrlFromEnv = String.fromEnvironment('API_BASE_URL');

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile App',
      home: const HealthScreen(),
    );
  }
}

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  late final Future<String> _healthFuture;

  @override
  void initState() {
    super.initState();
    _healthFuture = _fetchHealthStatus();
  }

  Future<String> _fetchHealthStatus() async {
    final fallbackHost = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    final fallbackBaseUrl = 'http://$fallbackHost:8800';
    final baseUrl =
        _apiBaseUrlFromEnv.isNotEmpty ? _apiBaseUrlFromEnv : fallbackBaseUrl;
    final uri = Uri.parse('$baseUrl/api/health');
    final client = HttpClient();
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();

    if (response.statusCode != 200) {
      return 'Unavailable';
    }

    final data = jsonDecode(body) as Map<String, dynamic>;
    return '${data['status']} (${data['service']})';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mobile')),
      body: Center(
        child: FutureBuilder<String>(
          future: _healthFuture,
          builder: (context, snapshot) {
            final text = snapshot.hasData ? snapshot.data! : 'Loading...';
            return Text('Hello World from Flutter Mobile\nAPI health: $text');
          },
        ),
      ),
    );
  }
}
