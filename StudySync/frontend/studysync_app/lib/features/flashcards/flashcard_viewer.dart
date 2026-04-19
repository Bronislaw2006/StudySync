//flashcard_viewer.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/flashcard_model.dart';

class FlashcardViewer extends StatefulWidget {
  final Flashcard card;

  const FlashcardViewer({super.key, required this.card});

  @override
  State<FlashcardViewer> createState() => _FlashcardViewerState();
}

class _FlashcardViewerState extends State<FlashcardViewer> {
  bool _showAnswer = false;

  void _flip() {
    setState(() => _showAnswer = !_showAnswer);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcard')),
      body: Center(
        child: GestureDetector(
          onTap: _flip,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            transitionBuilder: (child, animation) {
              final rotate = Tween<double>(
                begin: pi,
                end: 0,
              ).animate(animation);

              return AnimatedBuilder(
                animation: rotate,
                child: child,
                builder: (context, child) {
                  final isUnder = (ValueKey(_showAnswer) != child!.key);
                  var tilt = rotate.value;
                  if (isUnder) {
                    tilt = min(tilt, pi / 2);
                  }

                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(tilt),
                    alignment: Alignment.center,
                    child: child,
                  );
                },
              );
            },
            child: _FlashCardFace(
              key: ValueKey(_showAnswer),
              text: _showAnswer ? widget.card.answer : widget.card.question,
            ),
          ),
        ),
      ),
    );
  }
}

class _FlashCardFace extends StatelessWidget {
  final String text;

  const _FlashCardFace({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth > 520 ? 420.0 : screenWidth - 32;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: cardWidth.clamp(260.0, 420.0)),
      child: AspectRatio(
        aspectRatio: 1.65,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.deepPurple,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                blurRadius: 18,
                color: Colors.black26,
                offset: Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: cardWidth.clamp(220.0, 360.0),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
