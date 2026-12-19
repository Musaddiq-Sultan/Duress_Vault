/// Plain display models for the vault screens. In this prototype the lists
/// are always empty: adding files and saving notes are not built yet.
enum FileKind { image, video, other }

FileKind kindForMime(String mime) {
  if (mime.startsWith('image/')) return FileKind.image;
  if (mime.startsWith('video/')) return FileKind.video;
  return FileKind.other;
}

class VaultItem {
  final int id;
  final String name;
  final String mime;
  final int size;
  final int added;
  final int w, h, dur;
  bool fav;

  VaultItem({
    required this.id,
    required this.name,
    required this.mime,
    required this.size,
    required this.added,
    this.w = 0,
    this.h = 0,
    this.dur = 0,
    this.fav = false,
  });

  FileKind get kind => kindForMime(mime);
  bool get isMedia => kind != FileKind.other;
}

class Note {
  final int id;
  final String title;
  final String body;
  final int updated;
  final bool pinned;
  const Note({required this.id, required this.title, required this.body, required this.updated, this.pinned = false});
}
