import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class InputField extends StatefulWidget {
  final void Function(String text, String? imageUrl) onSend;
  const InputField({super.key, required this.onSend});

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  final TextEditingController _controller = TextEditingController();
  String? _imageUrl;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _imageUrl = picked.path;
      });
    }
  }

  void _send() {
    if (_controller.text.trim().isEmpty && _imageUrl == null) return;
    widget.onSend(_controller.text.trim(), _imageUrl);
    _controller.clear();
    setState(() {
      _imageUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.camera_alt),
            onPressed: _pickImage,
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: InputBorder.none,
              ),
              minLines: 1,
              maxLines: 4,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _send,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}