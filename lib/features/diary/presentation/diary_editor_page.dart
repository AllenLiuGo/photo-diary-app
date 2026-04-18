import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../domain/diary_state.dart';
import '../../share/presentation/widgets/share_sheet.dart';

class DiaryEditorPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? entry;
  const DiaryEditorPage({super.key, this.entry});

  @override
  ConsumerState<DiaryEditorPage> createState() => _DiaryEditorPageState();
}

class _DiaryEditorPageState extends ConsumerState<DiaryEditorPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedMood = 'neutral';
  final List<String> _tags = [];
  final List<String> _imageUrls = [];
  final _tagController = TextEditingController();
  bool _isEditing = false;
  DiaryEntry? _existingEntry;

  final _moods = [
    ('☀️', 'happy', '开心'),
    ('🌧️', 'sad', '难过'),
    ('⚡', 'angry', '生气'),
    ('🎉', 'excited', '激动'),
    ('🌙', 'tired', '疲惫'),
    ('💛', 'grateful', '感恩'),
    ('🌤️', 'neutral', '平静'),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.entry != null && widget.entry!['entry'] != null) {
      _existingEntry = widget.entry!['entry'] as DiaryEntry;
      _titleController.text = _existingEntry!.title;
      _contentController.text = _existingEntry!.content;
      _selectedDate = _existingEntry!.date;
      _selectedMood = _existingEntry!.mood;
      _tags.addAll(_existingEntry!.tags);
      _imageUrls.addAll(_existingEntry!.imageUrls);
      _isEditing = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _showShareSheet(BuildContext context) {
    if (_titleController.text.trim().isEmpty || _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请先保存日记再分享'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareSheet(
        diaryId: _existingEntry?.id ?? '',
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        date: _selectedDate,
        imageUrls: _imageUrls,
        tags: _tags,
        mood: _selectedMood,
      ),
    );
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入日记标题'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入日记内容'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final entry = DiaryEntry(
      id: _existingEntry?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      date: _selectedDate,
      mood: _selectedMood,
      tags: _tags,
      imageUrls: _imageUrls,
      userId: _existingEntry?.userId,
    );

    if (_isEditing) {
      ref.read(diaryProvider.notifier).updateDiary(entry);
    } else {
      ref.read(diaryProvider.notifier).addDiary(entry);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? '日记已更新' : '日记已保存'),
        backgroundColor: const Color(0xFF00B894),
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
        title: Text(_isEditing ? '编辑日记' : '写日记'),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check, size: 20),
            label: const Text('保存'),
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: '发布分享',
            onPressed: () => _showShareSheet(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date & Mood
            Row(
              children: [
                InkWell(
                  onTap: _selectDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: Color(0xFF6C63FF)),
                        const SizedBox(width: 6),
                        Text(
                          DateFormat('yyyy年MM月dd日').format(_selectedDate),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _moods.map((m) {
                        final isSelected = m.$2 == _selectedMood;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedMood = m.$2),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: isSelected
                                  ? Border.all(color: const Color(0xFF6C63FF), width: 1.5)
                                  : null,
                            ),
                            child: Text(m.$1, style: const TextStyle(fontSize: 20)),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: '日记标题...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
              ),
              maxLines: 2,
            ),
            Divider(color: Colors.grey.shade200),

            // Content
            TextField(
              controller: _contentController,
              style: const TextStyle(fontSize: 16, height: 1.8),
              decoration: const InputDecoration(
                hintText: '今天发生了什么？写下你的故事...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                fillColor: Colors.transparent,
              ),
              maxLines: null,
              minLines: 10,
            ),
            const SizedBox(height: 16),

            // Tags
            if (_tags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tags.map((tag) {
                  return Chip(
                    label: Text('#$tag'),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: () => setState(() => _tags.remove(tag)),
                    backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.08),
                    labelStyle: const TextStyle(color: Color(0xFF6C63FF), fontSize: 13),
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagController,
                    decoration: const InputDecoration(
                      hintText: '添加标签',
                      prefixIcon: Icon(Icons.tag, size: 18),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _addTag(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _addTag,
                  icon: const Icon(Icons.add_circle, color: Color(0xFF6C63FF)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Photo button
            OutlinedButton.icon(
              onPressed: () {
                // TODO: integrate image_picker
              },
              icon: const Icon(Icons.add_photo_alternate),
              label: const Text('添加照片'),
            ),
            if (_imageUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imageUrls.length,
                  itemBuilder: (context, i) {
                    return Container(
                      width: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey.shade200,
                      ),
                      child: Stack(
                        children: [
                          const Center(child: Icon(Icons.image, color: Colors.grey)),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => setState(() => _imageUrls.removeAt(i)),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 14, color: Colors.white),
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
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
