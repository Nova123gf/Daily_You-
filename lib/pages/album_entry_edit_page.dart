import 'package:daily_you/models/image.dart';
import 'package:daily_you/widgets/local_image_loader.dart';
import 'package:flutter/material.dart';

class AlbumEntryEditResult {
  final String text;
  final List<int> imageIds;

  const AlbumEntryEditResult({
    required this.text,
    required this.imageIds,
  });
}

class AlbumEntryEditPage extends StatefulWidget {
  const AlbumEntryEditPage({
    super.key,
    required this.initialText,
    required this.images,
    required this.selectedImageIds,
  });

  final String initialText;
  final List<EntryImage> images;
  final List<int> selectedImageIds;

  @override
  State<AlbumEntryEditPage> createState() => _AlbumEntryEditPageState();
}

class _AlbumEntryEditPageState extends State<AlbumEntryEditPage> {
  late final List<TextEditingController> _lineControllers;
  late final Set<int> _selectedImageIds = widget.selectedImageIds.toSet();

  @override
  void initState() {
    super.initState();
    final lines = widget.initialText.split('\n');
    _lineControllers = lines.isEmpty
        ? [TextEditingController()]
        : lines.map((line) => TextEditingController(text: line)).toList();
  }

  @override
  void dispose() {
    for (final controller in _lineControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addLine() {
    setState(() {
      _lineControllers.add(TextEditingController());
    });
  }

  void _removeLine(int index) {
    setState(() {
      final controller = _lineControllers.removeAt(index);
      controller.dispose();
      if (_lineControllers.isEmpty) {
        _lineControllers.add(TextEditingController());
      }
    });
  }

  void _save() {
    final text =
        _lineControllers.map((controller) => controller.text).join('\n');
    Navigator.of(context).pop(
      AlbumEntryEditResult(
        text: text,
        imageIds: _selectedImageIds.toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectableImages =
        widget.images.where((image) => image.id != null).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit album item'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (int index = 0; index < _lineControllers.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _lineControllers[index],
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _removeLine(index),
                    tooltip: 'Remove line',
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton.filledTonal(
              onPressed: _addLine,
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add line',
            ),
          ),
          const SizedBox(height: 12),
          if (selectableImages.isEmpty)
            const Text('This log has no images.')
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemCount: selectableImages.length,
              itemBuilder: (context, index) {
                final image = selectableImages[index];
                final imageId = image.id!;
                final selected = _selectedImageIds.contains(imageId);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedImageIds.remove(imageId);
                      } else {
                        _selectedImageIds.add(imageId);
                      }
                    });
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LocalImageLoader(imagePath: image.imgPath),
                      ),
                      if (!selected)
                        ColoredBox(
                          color: Colors.black.withValues(alpha: 0.48),
                        ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: selected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surface,
                          child: Icon(
                            selected
                                ? Icons.check_rounded
                                : Icons.circle_outlined,
                            size: 17,
                            color: selected
                                ? Theme.of(context).colorScheme.onPrimary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
