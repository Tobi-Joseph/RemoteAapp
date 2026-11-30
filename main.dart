import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const RemoteApp());
}

class RemoteApp extends StatelessWidget {
  const RemoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remote API Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087E8B)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const RemoteHomePage(),
    );
  }
}

class RemoteHomePage extends StatefulWidget {
  const RemoteHomePage({super.key});

  @override
  State<RemoteHomePage> createState() => _RemoteHomePageState();
}

class _RemoteHomePageState extends State<RemoteHomePage> {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  List<dynamic> _posts = [];
  bool _isLoading = false;
  bool _isSending = false;
  String _statusMessage = 'Tap GET to retrieve posts from the remote API.';
  String? _errorMessage;
  Map<String, dynamic>? _createdPost;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  Future<void> _fetchPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = 'Fetching data from the server...';
    });

    try {
      final uri = Uri.parse('$_baseUrl/posts?_limit=10');
      final response = await http.get(uri).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        if (!mounted) return;
        setState(() {
          _posts = decoded;
          _statusMessage = 'GET successful: ${_posts.length} posts received.';
        });
      } else {
        throw Exception('Server returned status ${response.statusCode}');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _statusMessage = 'Could not retrieve data.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendPost() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both a title and a message.')),
      );
      return;
    }

    setState(() {
      _isSending = true;
      _errorMessage = null;
      _createdPost = null;
    });

    try {
      final uri = Uri.parse('$_baseUrl/posts');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': title,
              'body': body,
              'userId': 1,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        if (!mounted) return;
        setState(() {
          _createdPost = decoded;
          _statusMessage = 'POST successful: the server accepted your data.';
        });
        _titleController.clear();
        _bodyController.clear();
      } else {
        throw Exception('Server returned status ${response.statusCode}');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _statusMessage = 'Could not send data.';
      });
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remote API Demo',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF087E8B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Connect to a server',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      )),
                  SizedBox(height: 7),
                  Text(
                    'This app demonstrates how Flutter retrieves and sends information using HTTP GET and POST requests.',
                    style: TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _sectionTitle('1. GET request', 'Retrieve posts from the remote server'),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _isLoading ? null : _fetchPosts,
              icon: const Icon(Icons.download),
              label: Text(_isLoading ? 'Loading...' : 'GET POSTS'),
            ),
            const SizedBox(height: 10),
            if (_isLoading) const LinearProgressIndicator(),
            _statusCard(),
            if (_posts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Received posts (${_posts.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ..._posts.map((post) => Card(
                    elevation: 0,
                    color: Colors.white,
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text('${post['id']}'),
                      ),
                      title: Text(
                        post['title']?.toString() ?? 'Untitled',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        post['body']?.toString() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )),
            ],
            const SizedBox(height: 22),
            _sectionTitle('2. POST request', 'Send new information to the remote server'),
            const SizedBox(height: 10),
            TextField(
              controller: _titleController,
              decoration: _inputDecoration('Post title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bodyController,
              minLines: 3,
              maxLines: 5,
              decoration: _inputDecoration('Write your message'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isSending ? null : _sendPost,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(_isSending ? 'Sending...' : 'SEND POST'),
            ),
            if (_isSending) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],
            if (_createdPost != null) ...[
              const SizedBox(height: 12),
              Card(
                color: const Color(0xFFE4F5EF),
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text('POST response received',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Response ID: ${_createdPost!['id']}'),
                      Text('Title: ${_createdPost!['title']}'),
                      Text('Body: ${_createdPost!['body']}'),
                      const SizedBox(height: 6),
                      const Text(
                        'Note: JSONPlaceholder is a testing API. It returns a simulated created record and does not permanently save it.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'API used: https://jsonplaceholder.typicode.com',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _statusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _errorMessage == null ? const Color(0xFFE8F3F4) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _errorMessage == null
            ? _statusMessage
            : '$_statusMessage\n$_errorMessage',
        style: TextStyle(
          color: _errorMessage == null ? const Color(0xFF075B64) : Colors.red.shade800,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
    );
  }
}
