import 'package:flutter/material.dart';
import '../state/models.dart';
import 'file_actions.dart';
import 'theme.dart';
import 'widgets.dart';

/// Full-screen viewer layout (pager, top bar, actions). Showing the actual
/// photo or playing the video is not built yet in this prototype.
class ViewerScreen extends StatefulWidget {
  final List<VaultItem> items;
  final int initial;
  const ViewerScreen({super.key, required this.items, required this.initial});
  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  late final PageController _page = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  bool _chrome = true;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  VaultItem get _cur => widget.items[_index];

  void _info() {
    final i = _cur;
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(i.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            _kv('Type', i.mime),
            _kv('Size', formatBytes(i.size)),
            if (i.w > 0) _kv('Dimensions', '${i.w} × ${i.h}'),
            if (i.dur > 0) _kv('Duration', formatDuration(i.dur)),
            _kv('Added', formatDate(i.added)),
          ]),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          SizedBox(width: 110, child: Text(k, style: const TextStyle(color: C.textMute))),
          Expanded(child: Text(v)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const Scaffold(backgroundColor: Colors.black);
    final item = _cur;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: _page,
          itemCount: widget.items.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) => GestureDetector(
            onTap: () => setState(() => _chrome = !_chrome),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(widget.items[i].kind == FileKind.video ? Icons.movie_outlined : Icons.image_outlined, size: 56, color: C.textMute),
                const SizedBox(height: 12),
                const Text('Preview coming soon', style: TextStyle(color: C.textMute)),
              ]),
            ),
          ),
        ),
        AnimatedOpacity(
          opacity: _chrome ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: IgnorePointer(
            ignoring: !_chrome,
            child: Column(children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black87, Colors.transparent]),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Row(children: [
                    const BackButton(color: Colors.white),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${_index + 1} of ${widget.items.length}', style: const TextStyle(color: C.textDim, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      icon: Icon(item.fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: item.fav ? C.accent : Colors.white),
                      onPressed: () => comingSoon(context, 'Favorites'),
                    ),
                    IconButton(icon: const Icon(Icons.info_outline_rounded, color: Colors.white), onPressed: _info),
                  ]),
                ),
              ),
              const Spacer(),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black87, Colors.transparent]),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                      _action(Icons.ios_share_rounded, 'Export', () => exportItems(context, [item])),
                      _action(Icons.open_in_new_rounded, 'Open with', () => comingSoon(context, 'Open with')),
                      _action(Icons.delete_outline_rounded, 'Delete', () => comingSoon(context, 'Delete'), color: C.danger),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap, {Color color = Colors.white}) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ]),
        ),
      );
}
