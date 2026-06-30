import 'package:daily_you/models/album.dart';
import 'package:daily_you/models/image.dart';
import 'package:daily_you/pages/album_add_entries_page.dart';
import 'package:daily_you/pages/album_entry_edit_page.dart';
import 'package:daily_you/pages/album_entry_page.dart';
import 'package:daily_you/providers/albums_provider.dart';
import 'package:daily_you/providers/entry_images_provider.dart';
import 'package:daily_you/widgets/entry_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AlbumDetailPage extends StatefulWidget {
  const AlbumDetailPage({super.key, required this.album});

  final Album album;

  @override
  State<AlbumDetailPage> createState() => _AlbumDetailPageState();
}

class _AlbumDetailPageState extends State<AlbumDetailPage> {
  bool _isEditing = false;

  Future<void> _showAddLogsDialog(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        allowSnapshotting: false,
        fullscreenDialog: true,
        builder: (context) => AlbumAddEntriesPage(album: widget.album),
      ),
    );
  }

  Future<void> _showEditAlbumEntryDialog(
    BuildContext context,
    AlbumEntryView view,
  ) async {
    final allImages = EntryImagesProvider.instance.getForEntry(view.entry);
    final selectedImageIds =
        AlbumsProvider.instance.getSelectedImageIds(widget.album, view.entry);

    if (!context.mounted) return;

    final result = await Navigator.of(context).push<AlbumEntryEditResult>(
      MaterialPageRoute(
        allowSnapshotting: false,
        fullscreenDialog: true,
        builder: (context) => AlbumEntryEditPage(
          initialText: view.displayEntry.text,
          images: allImages,
          selectedImageIds: selectedImageIds,
        ),
      ),
    );

    if (result == null) return;
    await AlbumsProvider.instance.updateEntry(
      widget.album,
      view.entry,
      result.text,
      result.imageIds,
    );
  }

  List<EntryImage> _albumImages(
    AlbumEntryView view, {
    AlbumsProvider? albumsProvider,
  }) {
    albumsProvider ??= AlbumsProvider.instance;
    final selectedIds =
        albumsProvider.getSelectedImageIds(widget.album, view.entry);
    final selectedSet = selectedIds.toSet();
    return EntryImagesProvider.instance
        .getForEntry(view.entry)
        .where((image) => selectedSet.contains(image.id))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final albumsProvider = context.watch<AlbumsProvider>();
    context.watch<EntryImagesProvider>();
    final views = albumsProvider.getEntryViews(widget.album);
    final imagesByEntryId = <int, List<EntryImage>>{
      for (final view in views)
        if (view.entry.id != null)
          view.entry.id!: _albumImages(view, albumsProvider: albumsProvider),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.album.name),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check_rounded : Icons.edit_rounded),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.playlist_add_rounded),
            onPressed: () => _showAddLogsDialog(context),
          ),
        ],
      ),
      body: views.isEmpty
          ? const Center(child: Text('No logs in this album yet.'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300,
                crossAxisSpacing: 1,
                mainAxisSpacing: 1,
                childAspectRatio: 1,
              ),
              itemCount: views.length,
              itemBuilder: (context, index) {
                final view = views[index];
                final images = imagesByEntryId[view.entry.id] ?? const [];
                return Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: () async {
                          if (_isEditing) {
                            await _showEditAlbumEntryDialog(context, view);
                            return;
                          }
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              allowSnapshotting: false,
                              builder: (context) => AlbumEntryPage(
                                album: widget.album,
                                view: view,
                                images: images,
                                onEdit: (ctx) async =>
                                    _showEditAlbumEntryDialog(ctx, view),
                              ),
                            ),
                          );
                        },
                        child: EntryCardWidget(
                          entry: view.displayEntry,
                          images: images,
                        ),
                      ),
                    ),
                    if (_isEditing)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              icon: const Icon(Icons.edit_rounded),
                              onPressed: () =>
                                  _showEditAlbumEntryDialog(context, view),
                            ),
                            const SizedBox(width: 4),
                            IconButton.filledTonal(
                              icon: const Icon(
                                  Icons.remove_circle_outline_rounded),
                              onPressed: () => AlbumsProvider.instance
                                  .removeEntry(widget.album, view.entry),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLogsDialog(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
