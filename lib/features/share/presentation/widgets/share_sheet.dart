import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/share_state.dart';

/// 底部弹出的分享面板：选择发布范围后回调
class ShareSheet extends ConsumerStatefulWidget {
  final String diaryId;
  final String title;
  final String content;
  final DateTime date;
  final List<String> imageUrls;
  final List<String> tags;
  final String mood;

  const ShareSheet({
    super.key,
    required this.diaryId,
    required this.title,
    required this.content,
    required this.date,
    required this.imageUrls,
    required this.tags,
    required this.mood,
  });

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  ShareScope? _selected;
  bool _publishing = false;

  Future<void> _publish() async {
    if (_selected == null) return;
    setState(() => _publishing = true);
    try {
      await ref.read(shareProvider.notifier).publish(
        diaryId: widget.diaryId,
        title: widget.title,
        content: widget.content,
        date: widget.date,
        imageUrls: widget.imageUrls,
        tags: widget.tags,
        mood: widget.mood,
        scope: _selected!,
      );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已发布到 ${_selected!.label} ✓'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF6C63FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('发布失败：$e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 拖拽条
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '发布到',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            '选择发布范围，发布后可在「发现」页查看',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 20),
          // 三个选项
          ...ShareScope.values.map((scope) => _ScopeOption(
            scope: scope,
            selected: _selected == scope,
            onTap: () => setState(() => _selected = scope),
          )),
          const SizedBox(height: 24),
          // 发布按钮
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _selected == null || _publishing ? null : _publish,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C63FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _publishing
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white,
                      ),
                    )
                  : const Text('发布', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  final ShareScope scope;
  final bool selected;
  final VoidCallback onTap;

  const _ScopeOption({
    required this.scope,
    required this.selected,
    required this.onTap,
  });

  String get _desc {
    switch (scope) {
      case ShareScope.public_:  return '所有人都可以看到你的日记';
      case ShareScope.friends:  return '仅好友可见，像朋友圈一样分享';
      case ShareScope.private_: return '仅自己可见，私密记录';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF6C63FF).withValues(alpha: 0.08)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF6C63FF) : Colors.grey.shade200,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(scope.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scope.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: selected ? const Color(0xFF6C63FF) : const Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _desc,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: Color(0xFF6C63FF), size: 20),
          ],
        ),
      ),
    );
  }
}
