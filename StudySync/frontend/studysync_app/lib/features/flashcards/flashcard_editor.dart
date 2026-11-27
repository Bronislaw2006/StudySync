//flashcard_editor.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/flashcard_model.dart';
import '../../services/flashcards_repository.dart';

class FlashcardEditor extends StatefulWidget {
  final Flashcard? card;
  const FlashcardEditor({super.key, this.card});

  @override
  State<FlashcardEditor> createState() => _FlashcardEditorState();
}

class _FlashcardEditorState extends State<FlashcardEditor> {
  late TextEditingController _q;
  late TextEditingController _a;

  @override
  void initState() {
    super.initState();
    _q = TextEditingController(text: widget.card?.question ?? '');
    _a = TextEditingController(text: widget.card?.answer ?? '');
  }

  @override
  void dispose() {
    _q.dispose();
    _a.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final question = _q.text.trim();
    final answer = _a.text.trim();
    if (question.isEmpty || answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both a question and an answer.'),
        ),
      );
      return;
    }

    final cards = await FlashcardsRepository.getFlashcards();

    if (widget.card == null) {
      cards.add(
        Flashcard(
          id: const Uuid().v4(),
          question: question,
          answer: answer,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      final i = cards.indexWhere((c) => c.id == widget.card!.id);
      final updated = Flashcard(
        id: widget.card!.id,
        question: question,
        answer: answer,
        createdAt: widget.card!.createdAt,
      );
      if (i >= 0) {
        cards[i] = updated;
      } else {
        cards.add(updated);
      }
    }

    await FlashcardsRepository.saveFlashcards(cards);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card == null ? 'New Flashcard' : 'Edit Flashcard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _save,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _q,
              decoration: const InputDecoration(labelText: 'Question'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _a,
                decoration: const InputDecoration(labelText: 'Answer'),
                maxLines: null,
                expands: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
