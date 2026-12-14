import 'package:flutter/material.dart';

import 'ai_service.dart';
import 'ai_text.dart';
import 'with_backoff.dart';

enum AiStatus { empty, loading, success, error }

class AiScreen extends StatefulWidget {
  const AiScreen({super.key, required this.service});

  final AiService service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final prompt = _prompt.text.trim();
    if (prompt.isEmpty) {
      _fail('Type a question first.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _status = AiStatus.loading);
    try {
      final answer = await withBackoff(() => widget.service.ask(prompt));
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body(ColorScheme colors) {
    return switch (_status) {
      AiStatus.empty => const Text('Ask a question to begin.'),
      AiStatus.loading => const Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Thinking...'),
          ],
        ),
      AiStatus.success => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(cleanAiAnswer(_answer)),
          ),
        ),
      AiStatus.error => Column(
          children: [
            Text(_error, style: TextStyle(color: colors.error)),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _ask, child: const Text('Try again')),
          ],
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final loading = _status == AiStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _prompt,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) {
                if (!loading) _ask();
              },
              decoration: const InputDecoration(
                labelText: 'Your question',
                hintText: 'e.g. What can I visit near Kuching Waterfront?',
                prefixIcon: Icon(Icons.chat),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: loading ? null : _ask,
              icon: const Icon(Icons.auto_awesome),
              label: Text(loading ? 'Asking...' : 'Ask'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Center(child: _body(colors)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
