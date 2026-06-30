import 'package:daily_you/models/album.dart';
import 'package:daily_you/pages/album_detail_page.dart';
import 'package:daily_you/pages/album_name_page.dart';
import 'package:daily_you/providers/albums_provider.dart';
import 'package:daily_you/providers/entry_images_provider.dart';
import 'package:daily_you/widgets/local_image_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AlbumsPage extends StatelessWidget {
  const AlbumsPage({super.key});

  Future<void> _showAlbumNameDialog(BuildContext context,
      {Album? album}) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        allowSnapshotting: false,
        fullscreenDialog: true,
        builder: (context) => AlbumNamePage(initialName: album?.name),
      ),
    );

    final name = result?.trim();
    if (name == null || name.isEmpty) return;
    if (album == null) {
      await AlbumsProvider.instance.add(name);
    } else {
      await AlbumsProvider.instance.update(album, name);
    }
  }

  Future<void> _deleteAlbum(BuildContext context, Album album) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete album?'),
        content: Text('This removes "${album.name}" but keeps your logs.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(MaterialLocalizations.of(context).deleteButtonTooltip),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      await AlbumsProvider.instance.remove(album);
    }
  }

  @override
  Widget build(BuildContext context) {
    final albumsProvider = context.watch<AlbumsProvider>();
    final imageProvider = context.watch<EntryImagesProvider>();
    final albums = albumsProvider.albums;

    return Scaffold(
      body: albums.isEmpty
          ? const Center(child: Text('No albums yet.'))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: albums.length,
              itemBuilder: (context, index) {
                final album = albums[index];
                final entries = albumsProvider.getEntries(album);
                final firstEntry = entries.firstOrNull;
                final firstImage = firstEntry?.id == null
                    ? null
                    : imageProvider.getFirstImageForEntry(firstEntry!.id!);

                return Card.filled(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () async {
                      await Navigator.of(context).push(MaterialPageRoute(
                        allowSnapshotting: false,
                        builder: (context) => AlbumDetailPage(album: album),
                      ));
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (firstImage != null)
                          LocalImageLoader(
                            imagePath: firstImage.imgPath,
                          )
                        else
                          ColoredBox(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            child: Icon(
                              Icons.photo_album_rounded,
                              size: 56,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSecondaryContainer,
                            ),
                          ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.68),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          right: 48,
                          bottom: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                album.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                '${albumsProvider.entryCount(album)} logs',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: PopupMenuButton<String>(
                            iconColor: Colors.white,
                            onSelected: (value) {
                              if (value == 'rename') {
                                _showAlbumNameDialog(context, album: album);
                              } else if (value == 'delete') {
                                _deleteAlbum(context, album);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'rename',
                                child: Text('Rename'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAlbumNameDialog(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
