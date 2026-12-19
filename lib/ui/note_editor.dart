import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/models.dart';
import 'theme.dart';
import 'widgets.dart';

/// Note editor layout. Saving and deleting notes are not built yet.
class NoteEditor extends StatefulWidget {
  final Note? note;
  const NoteEditor({super.key, this.note});
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final _title = TextEditingController(text: widget.note?.title ?? '');
  late final _body = TextEditingController(text: widget.note?.body ?? '');
  late bool _pinned = widget.note?.pinned ?? false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: _pinned ? 'Unpin' : 'Pin',
            icon: Icon(_pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, color: _pinned ? C.accent : null),
            onPressed: () => setState(() => _pinned = !_pinned),
          ),
          IconButton(
              tooltip: 'Save', icon: const Icon(Icons.check_rounded), onPressed: () => comingSoon(context, 'Saving notes')),
          IconButton(
              tooltip: 'Delete', icon: const Icon(Icons.delete_outline_rounded), onPressed: () => comingSoon(context, 'Deleting notes')),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            TextField(
              controller: _title,
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(hintText: 'Title', filled: false, border: InputBorder.none, focusedBorder: InputBorder.none),
            ),
            Expanded(
              child: TextField(
                controller: _body,
                inputFormatters: [LengthLimitingTextInputFormatter(500000)],
                autofocus: widget.note == null,
                maxLines: null,
                expands: true,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                enableSuggestions: false,
                autocorrect: false,
                enableIMEPersonalizedLearning: false,
                style: const TextStyle(fontSize: 16, height: 1.5, color: C.text),
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Write something private…',
                  filled: false,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
