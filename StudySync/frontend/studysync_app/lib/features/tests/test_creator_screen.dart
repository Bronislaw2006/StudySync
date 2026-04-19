// test_creator_screen.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../models/stored_test_model.dart';
import '../../models/test_question_model.dart';
import '../../models/groups_model.dart';
import '../../services/csv_test_parser.dart';
import '../../services/groups_repository.dart';
import '../../services/tests_repository.dart';

class TestCreatorScreen extends StatefulWidget {
  final String? groupId;
  final String? groupName;

  const TestCreatorScreen({super.key, this.groupId, this.groupName});

  @override
  State<TestCreatorScreen> createState() => _TestCreatorScreenState();
}

class _TestCreatorScreenState extends State<TestCreatorScreen> {
  final _titleController = TextEditingController();
  final _timerController = TextEditingController(text: '15');
  List<TestQuestion> _questions = [];
  bool _allowStudentViewResults = true;
  bool _allowStudentViewClassCharts = true;
  String? _error;
  bool _showManualCreator = false;

  // Manual question creation controllers
  final _questionController = TextEditingController();
  final _optionAController = TextEditingController();
  final _optionBController = TextEditingController();
  final _optionCController = TextEditingController();
  final _optionDController = TextEditingController();
  int _correctAnswerIndex = 0;
  QuestionDifficulty _difficulty = QuestionDifficulty.medium;

  Future<void> _pickCsv() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (result == null) return;
    final file = result.files.single;
    
    // On web, accessing file.path throws an exception
    final safePath = kIsWeb ? null : file.path;
    
    if (file.bytes == null) {
      setState(() => _error = 'Could not read the file on this platform.');
      return;
    }
    
    // Manually extract and validate extension
    final source = safePath?.isNotEmpty == true ? safePath! : file.name;
    final dot = source.lastIndexOf('.');
    final extension = dot != -1 && dot < source.length - 1 ? source.substring(dot + 1).toLowerCase() : '';
    
    if (extension != 'csv') {
      setState(() => _error = 'Invalid file type. Please upload a CSV file.');
      return;
    }

    try {
      final content = utf8.decode(file.bytes!);
      final parsed = CsvTestParser.parse(content);
      setState(() {
        _questions = parsed;
        _error = parsed.isEmpty ? 'No valid questions found in CSV' : null;
      });
      if (parsed.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loaded ${parsed.length} questions')),
        );
      }
    } catch (e) {
      setState(() => _error = 'Failed to parse CSV: $e');
    }
  }

  void _addManualQuestion() {
    if (_questionController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter a question');
      return;
    }
    if (_optionAController.text.trim().isEmpty ||
        _optionBController.text.trim().isEmpty ||
        _optionCController.text.trim().isEmpty ||
        _optionDController.text.trim().isEmpty) {
      setState(() => _error = 'Please fill all 4 options');
      return;
    }

    setState(() {
      _questions.add(
        TestQuestion(
          id: const Uuid().v4(),
          question: _questionController.text.trim(),
          options: [
            _optionAController.text.trim(),
            _optionBController.text.trim(),
            _optionCController.text.trim(),
            _optionDController.text.trim(),
          ],
          correctIndex: _correctAnswerIndex,
          difficulty: _difficulty,
        ),
      );
      // Clear the form
      _questionController.clear();
      _optionAController.clear();
      _optionBController.clear();
      _optionCController.clear();
      _optionDController.clear();
      _correctAnswerIndex = 0;
      _difficulty = QuestionDifficulty.medium;
      _error = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Question ${_questions.length} added')),
    );
  }

  void _removeQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  Future<void> _create() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Enter a test title');
      return;
    }

    final minutes = int.tryParse(_timerController.text);
    if (minutes == null || minutes < 1 || minutes > 180) {
      setState(() => _error = 'Enter valid time (1-180 minutes)');
      return;
    }

    if (_questions.isEmpty) {
      setState(() => _error = 'Add at least one question');
      return;
    }

    final auth = context.read<AuthController>();
    final isGroupTest = widget.groupId != null;
    if (isGroupTest && !(auth.isAdmin || auth.isTeacher)) {
      setState(() => _error = 'Only teachers can create tests inside groups.');
      return;
    }

    final test = StoredTest(
      id: const Uuid().v4(),
      title: title,
      creatorUsername: auth.username ?? '',
      groupId: widget.groupId,
      questions: _questions,
      timeMinutes: minutes,
      createdAt: DateTime.now(),
      allowStudentViewResults: _allowStudentViewResults,
      allowStudentViewClassCharts: _allowStudentViewClassCharts,
      source: 'manual',
    );

    await TestsRepository.saveTest(test);

    if (widget.groupId != null) {
      await _addGroupTestRef(test);
    }

    if (mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Test created successfully')),
      );
    }
  }

  Future<void> _addGroupTestRef(StoredTest test) async {
    if (widget.groupId == null) return;
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    try {
      await GroupsRepository.addTest(
        widget.groupId!,
        GroupTest(id: test.id, title: test.title, createdAt: test.createdAt),
        actorUsername,
      );
    } catch (_) {}
  }

  void _addSampleQuestions() {
    setState(() {
      _questions = [
        TestQuestion(
          id: const Uuid().v4(),
          question: 'What is 2 + 2?',
          options: ['3', '4', '5', '6'],
          correctIndex: 1,
          difficulty: QuestionDifficulty.easy,
        ),
        TestQuestion(
          id: const Uuid().v4(),
          question: 'Which is a programming language?',
          options: ['HTML', 'Dart', 'CSS', 'XML'],
          correctIndex: 1,
          difficulty: QuestionDifficulty.medium,
        ),
        TestQuestion(
          id: const Uuid().v4(),
          question: 'What does OOP stand for?',
          options: [
            'Object-Oriented Programming',
            'Open Office Protocol',
            'Other Operations Plan',
            'Object Output Process',
          ],
          correctIndex: 0,
          difficulty: QuestionDifficulty.hard,
        ),
      ];
      _error = null;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _timerController.dispose();
    _questionController.dispose();
    _optionAController.dispose();
    _optionBController.dispose();
    _optionCController.dispose();
    _optionDController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGroupTest = widget.groupId != null;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isGroupTest ? 'Create Group Test' : 'Create Test'),
        backgroundColor: colors.surface,
        actions: [
          if (_questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                label: Text('${_questions.length} questions'),
                backgroundColor: colors.primaryContainer,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: Responsive.paddingAll(
          context,
          mobile: 12,
          tablet: 20,
          desktop: 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Test Title
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Test title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.quiz),
              ),
            ),
            const SizedBox(height: 16),

            // Time Limit
            TextField(
              controller: _timerController,
              decoration: const InputDecoration(
                labelText: 'Time limit (minutes)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timer),
                hintText: '15',
              ),
              keyboardType: TextInputType.number,
            ),

            if (isGroupTest) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Students can view their own results'),
                value: _allowStudentViewResults,
                onChanged: (v) => setState(() => _allowStudentViewResults = v),
              ),
              SwitchListTile(
                title: const Text('Students can view class charts'),
                value: _allowStudentViewClassCharts,
                onChanged: (v) =>
                    setState(() => _allowStudentViewClassCharts = v),
              ),
            ],

            const SizedBox(height: 24),

            // Question Source Selection
            const Text(
              'Add Questions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Toggle between manual and CSV
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: Responsive.isCompactWidth(context)
                      ? double.infinity
                      : 220,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _showManualCreator = true),
                    icon: const Icon(Icons.edit),
                    label: const Text('Type Questions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _showManualCreator
                          ? colors.primary
                          : colors.surfaceContainerHighest,
                      foregroundColor: _showManualCreator
                          ? colors.onPrimary
                          : colors.onSurface,
                    ),
                  ),
                ),
                SizedBox(
                  width: Responsive.isCompactWidth(context)
                      ? double.infinity
                      : 220,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _showManualCreator = false),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload CSV'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: !_showManualCreator
                          ? colors.primaryContainer
                          : null,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Manual Question Creator
            if (_showManualCreator) _buildManualQuestionCreator(colors),

            // CSV Upload (when not in manual mode)
            if (!_showManualCreator) ...[
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickCsv,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload CSV'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _addSampleQuestions,
                    icon: const Icon(Icons.add),
                    label: const Text('Add sample'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'CSV format: question,opt1,opt2,opt3,opt4,correctIndex(0-3),difficulty(easy|medium|hard)',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: colors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(color: colors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Questions List
            if (_questions.isNotEmpty) ...[
              const Text(
                'Questions Preview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...List.generate(_questions.length, (index) {
                final q = _questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getDifficultyColor(q.difficulty),
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      q.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'Answer: ${q.options[q.correctIndex]} • ${q.difficulty.name}',
                      style: TextStyle(color: colors.primary),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline, color: colors.error),
                      onPressed: () => _removeQuestion(index),
                    ),
                  ),
                );
              }),
            ],

            const SizedBox(height: 24),

            // Create Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _create,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                ),
                child: const Text(
                  'Create Test',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualQuestionCreator(ColorScheme colors) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Question',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Question Text
            TextField(
              controller: _questionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Question',
                border: OutlineInputBorder(),
                hintText: 'Enter your question here...',
              ),
            ),
            const SizedBox(height: 16),

            // Options
            const Text(
              'Options (select the correct answer)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            _buildOptionField('A', _optionAController, 0, colors),
            const SizedBox(height: 8),
            _buildOptionField('B', _optionBController, 1, colors),
            const SizedBox(height: 8),
            _buildOptionField('C', _optionCController, 2, colors),
            const SizedBox(height: 8),
            _buildOptionField('D', _optionDController, 3, colors),

            const SizedBox(height: 16),

            // Difficulty
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Text('Difficulty:'),
                ChoiceChip(
                  label: const Text('Easy'),
                  selected: _difficulty == QuestionDifficulty.easy,
                  onSelected: (_) =>
                      setState(() => _difficulty = QuestionDifficulty.easy),
                ),
                ChoiceChip(
                  label: const Text('Medium'),
                  selected: _difficulty == QuestionDifficulty.medium,
                  onSelected: (_) =>
                      setState(() => _difficulty = QuestionDifficulty.medium),
                ),
                ChoiceChip(
                  label: const Text('Hard'),
                  selected: _difficulty == QuestionDifficulty.hard,
                  onSelected: (_) =>
                      setState(() => _difficulty = QuestionDifficulty.hard),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Add Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addManualQuestion,
                icon: const Icon(Icons.add),
                label: const Text('Add Question'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionField(
    String label,
    TextEditingController controller,
    int index,
    ColorScheme colors,
  ) {
    return Row(
      children: [
        Radio<int>(
          value: index,
          // ignore: deprecated_member_use
          groupValue: _correctAnswerIndex,
          // ignore: deprecated_member_use
          onChanged: (v) => setState(() => _correctAnswerIndex = v!),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _correctAnswerIndex == index
                ? colors.primaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: _correctAnswerIndex == index
                  ? colors.primary
                  : colors.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Option $label',
              border: const OutlineInputBorder(),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getDifficultyColor(QuestionDifficulty difficulty) {
    switch (difficulty) {
      case QuestionDifficulty.easy:
        return Colors.green;
      case QuestionDifficulty.medium:
        return Colors.orange;
      case QuestionDifficulty.hard:
        return Colors.red;
    }
  }
}
