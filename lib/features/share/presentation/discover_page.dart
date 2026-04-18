import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../domain/share_state.dart';
import 'widgets/comment_dialog.dart';

/// 发现页 - 浏览分享内容
class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(shareTabProvider);
    final entriesAsync = ref.watch(shareProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          '发现',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF1A1A2E)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab 切换
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: ShareScope.values.asMap().entries.map((e) {
                final idx = e.key;
                final scope = e.value;
                final isSelected = currentTab == idx;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      ref.read(shareTabProvider.notifier).state = idx;
                      ref.read(shareProvider.notifier).switchTab(idx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        scope.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : Colors.grey.shade500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // 列表
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                    const SizedBox(height: 16),
                    Text('加载失败: $e'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => ref.read(shareProvider.notifier).refresh(),
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return _EmptyState(scope: ShareScope.values[currentTab]);
                }
                return RefreshIndicator(
                  onRefresh: () => ref.read(shareProvider.notifier).refresh(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    itemBuilder: (ctx, i) => _ShareCard(
                      entry: entries[i],
                      onLike: () => ref.read(shareProvider.notifier).toggleLike(entries[i]),
                      onComment: () => _showComment(context, entries[i]),
                      onCollect: () => ref.read(shareProvider.notifier).toggleCollect(entries[i]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showComment(BuildContext context, SharedEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentDialog(entry: entry),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ShareScope scope;
  const _EmptyState({required this.scope});

  @override
  Widget build(BuildContext context) {
    final hint = {
      ShareScope.public_: '还没有公开分享的内容',
      ShareScope.friends: '还没有朋友圈内容',
      ShareScope.private_: '还没有私密收藏',
    }[scope]!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.explore_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(hint, style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 8),
          Text('快去分享你的日记吧', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}

/// 分享卡片
class _ShareCard extends StatelessWidget {
  final SharedEntry entry;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onCollect;

  const _ShareCard({
    required this.entry,
    required this.onLike,
    required this.onComment,
    required this.onCollect,
  });

  @override
  Widget build(BuildContext context) {
    final isLiked = entry.likedUserIds.isNotEmpty; // 简化判断
    final isCollected = entry.collectedUserIds.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 用户信息 + 范围标签
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                    backgroundImage: entry.userAvatar.isNotEmpty
                        ? NetworkImage(entry.userAvatar) : null,
                    child: entry.userAvatar.isEmpty
                        ? Text(entry.userName.isNotEmpty ? entry.userName[0].toUpperCase() : '?',
                            style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.w600))
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.userName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        Text(DateFormat('MM-dd HH:mm').format(entry.date),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(entry.scope.emoji, style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 4),
                        Text(entry.scope.label,
                            style: const TextStyle(fontSize: 11, color: Color(0xFF6C63FF))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // 标题
              Text(entry.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E)),
                maxLines: 2, overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // 内容
              Text(entry.content,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
                maxLines: 4, overflow: TextOverflow.ellipsis,
              ),
              // 图片
              if (entry.imageUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: entry.imageUrls.length > 4 ? 4 : entry.imageUrls.length,
                    itemBuilder: (ctx, i) => Container(
                      width: 100, height: 100,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade200,
                      ),
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                ),
              ],
              // 标签
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: entry.tags.map((t) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('#$t', style: const TextStyle(fontSize: 12, color: Color(0xFF6C63FF))),
                  )).toList(),
                ),
              ],
              const SizedBox(height: 14),
              // 互动按钮
              Row(
                children: [
                  _ActionBtn(
                    icon: isLiked ? Icons.favorite : Icons.favorite_border,
                    count: entry.likes,
                    color: isLiked ? Colors.red : Colors.grey.shade500,
                    onTap: onLike,
                  ),
                  const SizedBox(width: 20),
                  _ActionBtn(
                    icon: Icons.chat_bubble_outline,
                    count: entry.commentCount,
                    color: Colors.grey.shade500,
                    onTap: onComment,
                  ),
                  const SizedBox(width: 20),
                  _ActionBtn(
                    icon: isCollected ? Icons.bookmark : Icons.bookmark_border,
                    count: entry.collections,
                    color: isCollected ? const Color(0xFF6C63FF) : Colors.grey.shade500,
                    onTap: onCollect,
                  ),
                  const Spacer(),
                  // 关联按钮
                  if (entry.relatedDiaryIds.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.link, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text('${entry.relatedDiaryIds.length} 篇关联',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.count,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 4),
          Text('$count', style: TextStyle(fontSize: 13, color: color)),
        ],
      ),
    );
  }
}
