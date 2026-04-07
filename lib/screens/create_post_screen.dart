import 'package:flutter/material.dart';
import '../models/service_result.dart';
import '../services/post_action_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _urlController = TextEditingController();
  final _textController = TextEditingController();
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    ServiceResult result = await PostActionService().createPost(
      _titleController.text,
      url: _urlController.text.isNotEmpty ? _urlController.text : null,
      text: _textController.text.isNotEmpty ? _textController.text : null,
    );

    setState(() => _isLoading = false);

    if (result.success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Post submitted successfully!")),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message ?? "Failed to submit post.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Submit to HN")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (v) => v!.isEmpty ? "Title is required" : null,
              ),
              TextFormField(
                controller: _urlController,
                decoration: const InputDecoration(labelText: "URL (Optional)"),
              ),
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(8.0), child: Text("OR"))),
              TextFormField(
                controller: _textController,
                decoration: const InputDecoration(labelText: "Text (Optional)"),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _submit, child: const Text("Submit Post")),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    _textController.dispose();
    super.dispose();
  }
}
