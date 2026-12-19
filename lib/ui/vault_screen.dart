import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../state/models.dart';
import 'file_actions.dart';
import 'note_editor.dart';
import 'theme.dart';
import 'vault_settings_screen.dart';
import 'viewer_screen.dart';
import 'widgets.dart';

enum _MediaFilter { all, photos, videos, favorites }

/// The open vault: Media, Files and Notes tabs. Prototype: the lists are empty
/// and adding content is "coming soon"; tabs, filters and screens all work.
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});
  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  int _tab = 0;
  final Set<int> _selected = {};
  _MediaFilter _filter = _MediaFilter.all;

  // Nothing can be added yet, so these stay empty.
  final List<VaultItem> _items = [];
  final List<Note> _notes = [];

  List<VaultItem> get _media => _items.where((e) => e.isMedia).toList();
  List<VaultItem> get _others => _items.where((e) => !e.isMedia).toList();

  bool get _selecting => _selected.isNotEmpty;

  /// Back first leaves selection mode, then returns to the first tab; only then
  /// does it count towards closing the app.
  bool _backWithin() {
    if (_selecting) {
      setState(_selected.clear);
      return true;
    }
    if (_tab != 0) {
      setState(() => _tab = 0);
      return true;
    }
    return false;
  }

  List<VaultItem> get _mediaItems => switch (_filter) {
        _MediaFilter.all => _media,
        _MediaFilter.photos => _media.where((e) => e.kind == FileKind.image).toList(),
        _MediaFilter.videos => _media.where((e) => e.kind == FileKind.video).toList(),
        _MediaFilter.favorites => _media.where((e) => e.fav).toList(),
      };

  void _toggle(VaultItem i) => setState(() => _selected.contains(i.id) ? _selected.remove(i.id) : _selected.add(i.id));

  List<VaultItem> get _selectedItems => _items.where((e) => _selected.contains(e.id)).toList();

  void _openItem(List<VaultItem> list, int index) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ViewerScreen(items: list, initial: index)));

  void _fileActions(VaultItem i) {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: IconBadge(_iconFor(i)),
            title: Text(i.name, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${formatBytes(i.size)} · ${formatDate(i.added)}'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.open_in_new_rounded),
            title: const Text('Open with…'),
            onTap: () {
              Navigator.pop(c);
              comingSoon(context, 'Open with');
            },
          ),
          ListTile(
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Export'),
            onTap: () {
              Navigator.pop(c);
              exportItems(context, [i]);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: C.danger),
            title: const Text('Delete', style: TextStyle(color: C.danger)),
            onTap: () {
              Navigator.pop(c);
              comingSoon(context, 'Delete');
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppController.I;
    return ExitOnDoubleBack(
      onBack: _backWithin,
      child: Scaffold(
        appBar: _selecting ? _selectionBar() : _mainBar(app.vaultName, app.vaultColor),
        body: IndexedStack(index: _tab, children: [_mediaTab(), _filesTab(), _notesTab()]),
        floatingActionButton: _selecting ? null : _fab(),
        bottomNavigationBar: _navBar(),
      ),
    );
  }

  Widget _navBar() => NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() {
          _tab = i;
          _selected.clear();
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.photo_library_outlined), selectedIcon: Icon(Icons.photo_library_rounded), label: 'Media'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), selectedIcon: Icon(Icons.folder_rounded), label: 'Files'),
          NavigationDestination(icon: Icon(Icons.sticky_note_2_outlined), selectedIcon: Icon(Icons.sticky_note_2_rounded), label: 'Notes'),
        ],
      );

  PreferredSizeWidget _mainBar(String name, int color) => AppBar(
        titleSpacing: 20,
        title: Row(children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: Color(color), shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Flexible(child: Text(name, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Vault settings',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VaultSettingsScreen())),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              tooltip: 'Lock',
              style: IconButton.styleFrom(backgroundColor: C.primary.withValues(alpha: 0.18)),
              icon: const Icon(Icons.lock_rounded, color: C.primaryBright),
              onPressed: AppController.I.lock,
            ),
          ),
        ],
      );

  PreferredSizeWidget _selectionBar() => AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(_selected.clear)),
        title: Text('${_selected.length} selected'),
        actions: [
          IconButton(
            tooltip: 'Select all',
            icon: const Icon(Icons.select_all_rounded),
            onPressed: () => setState(() => _selected.addAll((_tab == 0 ? _mediaItems : _others).map((e) => e.id))),
          ),
          IconButton(tooltip: 'Export', icon: const Icon(Icons.ios_share_rounded), onPressed: () => exportItems(context, _selectedItems)),
          IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded, color: C.danger),
              onPressed: () => comingSoon(context, 'Delete')),
        ],
      );

  Widget _fab() {
    final (icon, label, onTap) = switch (_tab) {
      0 => (Icons.add_photo_alternate_rounded, 'Add', () => comingSoon(context, 'Adding photos and videos')),
      1 => (Icons.note_add_rounded, 'Add', () => comingSoon(context, 'Adding files')),
      _ => (Icons.edit_rounded, 'New note', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NoteEditor()))),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: C.gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: C.primary.withValues(alpha: 0.4), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: FloatingActionButton.extended(
        heroTag: 'fab',
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        highlightElevation: 0,
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ------------------------------------------------------------------ media

  Widget _mediaTab() {
    final list = _mediaItems;
    return Column(children: [
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          children: [
            for (final f in _MediaFilter.values)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(switch (f) {
                    _MediaFilter.all => 'All · ${_media.length}',
                    _MediaFilter.photos => 'Photos',
                    _MediaFilter.videos => 'Videos',
                    _MediaFilter.favorites => 'Favorites',
                  }),
                  selected: _filter == f,
                  showCheckmark: false,
                  side: BorderSide(color: _filter == f ? Colors.transparent : C.outline),
                  selectedColor: C.primary.withValues(alpha: 0.25),
                  backgroundColor: C.surface,
                  labelStyle: TextStyle(color: _filter == f ? C.text : C.textDim, fontWeight: FontWeight.w500),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? EmptyState(
                icon: Icons.photo_library_outlined,
                title: _filter == _MediaFilter.all ? 'No photos or videos yet' : 'Nothing here',
                subtitle: _filter != _MediaFilter.all ? 'Try another filter.' : 'Tap Add to bring in photos and videos.',
              )
            : LayoutBuilder(builder: (context, box) {
                final cols = box.maxWidth > 600 ? 5 : (box.maxWidth > 400 ? 4 : 3);
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(3, 0, 3, 100),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: cols, mainAxisSpacing: 3, crossAxisSpacing: 3),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final item = list[i];
                    return _MediaTile(
                      key: ValueKey(item.id),
                      item: item,
                      selected: _selected.contains(item.id),
                      selecting: _selecting,
                      onTap: () => _selecting ? _toggle(item) : _openItem(list, i),
                      onLongPress: () => _toggle(item),
                    );
                  },
                );
              }),
      ),
    ]);
  }

  // ------------------------------------------------------------------ files

  IconData _iconFor(VaultItem i) {
    final m = i.mime;
    if (m.startsWith('image/')) return Icons.image_outlined;
    if (m.startsWith('video/')) return Icons.movie_outlined;
    if (m.startsWith('audio/')) return Icons.audiotrack_rounded;
    if (m == 'application/pdf') return Icons.picture_as_pdf_outlined;
    if (m.startsWith('text/')) return Icons.description_outlined;
    if (m.contains('zip') || m.contains('compressed') || m.contains('tar')) return Icons.folder_zip_outlined;
    if (m.contains('sheet') || m.contains('excel')) return Icons.table_chart_outlined;
    if (m.contains('word') || m.contains('document')) return Icons.article_outlined;
    return Icons.insert_drive_file_outlined;
  }

  Widget _filesTab() {
    final list = _others;
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.folder_open_outlined,
        title: 'No files yet',
        subtitle: 'Tap Add to bring in documents, audio and other files.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, i) {
        final f = list[i];
        final sel = _selected.contains(f.id);
        return Material(
          color: sel ? C.primary.withValues(alpha: 0.18) : C.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: sel ? C.primary : C.outline)),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: sel ? const IconBadge(Icons.check_rounded, color: C.primaryBright) : IconBadge(_iconFor(f)),
            title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${formatBytes(f.size)} · ${formatDate(f.added)}'),
            trailing: _selecting ? null : const Icon(Icons.more_vert_rounded, color: C.textMute),
            onTap: () => _selecting ? _toggle(f) : _fileActions(f),
            onLongPress: () => _toggle(f),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------------ notes

  Widget _notesTab() {
    final list = _notes;
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.sticky_note_2_outlined,
        title: 'No notes yet',
        subtitle: 'Passwords, codes and private thoughts.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final n = list[i];
        return Material(
          color: C.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: C.outline)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => NoteEditor(note: n))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  if (n.pinned) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.push_pin_rounded, size: 16, color: C.accent)),
                  Expanded(
                    child: Text(n.title.isEmpty ? 'Untitled' : n.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                  Text(formatDate(n.updated), style: const TextStyle(color: C.textMute, fontSize: 12)),
                ]),
                if (n.body.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(n.body, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.textDim, height: 1.35)),
                ],
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// One grid cell. Thumbnails are not built yet, so it shows a type icon.
class _MediaTile extends StatelessWidget {
  final VaultItem item;
  final bool selected;
  final bool selecting;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _MediaTile({
    super.key,
    required this.item,
    required this.selected,
    required this.selecting,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(fit: StackFit.expand, children: [
          Container(color: C.surface2),
          Icon(item.kind == FileKind.video ? Icons.movie_outlined : Icons.image_outlined, color: C.textMute),
          if (item.kind == FileKind.video && item.dur > 0)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(6)),
                child: Text(formatDuration(item.dur), style: const TextStyle(fontSize: 11, color: Colors.white)),
              ),
            ),
          if (item.fav) const Positioned(right: 6, bottom: 6, child: Icon(Icons.favorite_rounded, size: 16, color: C.accent)),
          if (selecting)
            Container(
              color: selected ? C.primary.withValues(alpha: 0.35) : Colors.transparent,
              alignment: Alignment.topRight,
              padding: const EdgeInsets.all(6),
              child: Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: Colors.white, size: 22),
            ),
        ]),
      );
}
