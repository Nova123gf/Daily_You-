import 'package:daily_you/models/album.dart';
import 'package:daily_you/models/image.dart';
import 'package:daily_you/pages/image_view_page.dart';
import 'package:daily_you/providers/albums_provider.dart';
import 'package:daily_you/time_manager.dart';
import 'package:daily_you/widgets/local_image_loader.dart';
import 'package:daily_you/widgets/mood_icon.dart';
import 'package:daily_you/widgets/scaled_markdown.dart';
import 'package:flutter/material.dart';

class AlbumEntryPage extends StatelessWidget {
  const AlbumEntryPage({
    super.key,
    required this.album,
    required this.view,
    required this.images,
    required this.onEdit,
  });

  final Album album;
  final AlbumEntryView view;
  final List<EntryImage> images;
  final Future<void> Function(BuildContext context) onEdit;

  @override
  Widget build(BuildContext context) {
    final entry = view.displayEntry;
    return Scaffold(
      appBar: AppBar(
        title: Text(album.name),
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => onEdit(ctx),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (images.length > 1) _imagesList(context, images),
                    if (images.length == 1)
                      GestureDetector(
                        child: Center(
                          child: SizedBox(
                            height: 220,
                            width: 220,
                            child: Card.filled(
                              clipBehavior: Clip.antiAlias,
                              child: LocalImageLoader(
                                imagePath: images.first.imgPath,
                              ),
                            ),
                          ),
                        ),
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                            allowSnapshotting: false,
                            fullscreenDialog: true,
                            builder: (context) =>
                                ImageViewPage(images: images, index: 0),
                          ));
                        },
                      ),
                    Card.filled(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                TimeManager.formatDateWithWeekday(
                                  entry.timeCreate,
                                  context,
                                ),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            MoodIcon(moodValue: entry.mood, size: 24),
                          ],
                        ),
                      ),
                    ),
                    if (entry.text.isNotEmpty)
                      Card.filled(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: ScaledMarkdown(data: entry.text),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagesList(BuildContext context, List<EntryImage> images) {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          final image = images[index];
          return SizedBox(
            width: 170,
            child: GestureDetector(
              child: Card.filled(
                clipBehavior: Clip.antiAlias,
                child: LocalImageLoader(imagePath: image.imgPath),
              ),
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                  allowSnapshotting: false,
                  fullscreenDialog: true,
                  builder: (context) =>
                      ImageViewPage(images: images, index: index),
                ));
              },
            ),
          );
        },
      ),
    );
  }
}
