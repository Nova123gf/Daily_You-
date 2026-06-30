import 'package:flutter/material.dart';

class AlbumNamePage extends StatefulWidget {
  const AlbumNamePage({super.key, this.initialName});

  final String? initialName;

  @override
  State<AlbumNamePage> createState() => _AlbumNamePageState();
}

class _AlbumNamePageState extends State<AlbumNamePage> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialName != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Rename album' : 'New album'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _save,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Album name'),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
      ),
    );
  }
}
