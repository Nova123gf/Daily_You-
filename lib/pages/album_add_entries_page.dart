import 'package:daily_you/models/album.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/providers/albums_provider.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_images_provider.dart';
import 'package:daily_you/widgets/entry_card_widget.dart';
import 'package:flutter/material.dart';

enum AlbumAddFilter { both, logsOnly, imagesOnly }

class AlbumAddEntriesPage extends StatefulWidget {
  const AlbumAddEntriesPage({super.key, required this.album});

  final Album album;

  @override
  State<AlbumAddEntriesPage> createState() => _AlbumAddEntriesPageState();
}

class _AlbumAddEntriesPageState extends State<AlbumAddEntriesPage> {
  final Set<int> _selected = {};
  AlbumAddFilter _filter = AlbumAddFilter.both;

  List<Entry> _filteredEntries() {
    final albumsProvider = AlbumsProvider.instance;
    final entryImagesProvider = EntryImagesProvider.instance;
    return EntriesProvider.instance.entries.where((entry) {
      if (albumsProvider.containsEntry(widget.album, entry)) return false;
      final hasImages = entryImagesProvider.getForEntry(entry).isNotEmpty;
      return switch (_filter) {
        AlbumAddFilter.logsOnly => !hasImages,
        AlbumAddFilter.imagesOnly => hasImages,
        AlbumAddFilter.both => true,
      };
    }).toList();
  }

  Future<void> _addSelected() async {
    final entriesById = {
      for (final entry in EntriesProvider.instance.entries) entry.id: entry
    };
    final entriesToAdd =
        _selected.map((id) => entriesById[id]).whereType<Entry>().toList();
    await AlbumsProvider.instance.addEntries(widget.album, entriesToAdd);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries();
    final entryImagesProvider = EntryImagesProvider.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${_selected.length}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _selected.isEmpty ? null : _addSelected,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: SegmentedButton<AlbumAddFilter>(
              segments: const [
                ButtonSegment(
                  value: AlbumAddFilter.both,
                  icon: Icon(Icons.grid_view_rounded),
                  label: Text('Both'),
                ),
                ButtonSegment(
                  value: AlbumAddFilter.logsOnly,
                  icon: Icon(Icons.notes_rounded),
                  label: Text('Logs'),
                ),
                ButtonSegment(
                  value: AlbumAddFilter.imagesOnly,
                  icon: Icon(Icons.image_rounded),
                  label: Text('Images'),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (value) {
                setState(() {
                  _filter = value.first;
                  _selected.clear();
                });
              },
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? const Center(child: Text('No matching logs.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      crossAxisSpacing: 1,
                      mainAxisSpacing: 1,
                      childAspectRatio: 1,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final isSelected = _selected.contains(entry.id);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selected.remove(entry.id);
                            } else {
                              _selected.add(entry.id!);
                            }
                          });
                        },
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: EntryCardWidget(
                                entry: entry,
                                images: entryImagesProvider.getForEntry(entry),
                              ),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context)
                                        .colorScheme
                                        .surface
                                        .withValues(alpha: 0.88),
                                child: Icon(
                                  isSelected
                                      ? Icons.check_rounded
                                      : Icons.circle_outlined,
                                  size: 20,
                                  color: isSelected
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
          ),
        ],
      ),
    );
  }
}
