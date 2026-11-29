import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../models/ward_post.dart';
import '../../../../services/ward_post_service.dart';

class AdminPostsScreen extends StatefulWidget {
  const AdminPostsScreen({super.key});

  @override
  State<AdminPostsScreen> createState() => _AdminPostsScreenState();
}

class _AdminPostsScreenState extends State<AdminPostsScreen> {
  String _statusTab = WardPostStatus.pending;

  Future<void> _approve(WardPost post) async {
    try {
      await WardPostService.approvePost(post.id);
      _showMessage('Đã duyệt bài đăng và hiển thị công khai.');
    } catch (e) {
      _showMessage('Lỗi khi duyệt bài: $e');
    }
  }

  Future<void> _reject(WardPost post) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Từ chối bài đăng?'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Lý do từ chối (tùy chọn)',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Từ chối'),
          ),
        ],
      ),
    );
    final note = controller.text.trim();
    controller.dispose();
    if (ok != true) return;

    try {
      await WardPostService.rejectPost(post.id, note: note);
      _showMessage('Đã chuyển bài đăng sang mục Từ chối.');
    } catch (e) {
      _showMessage('Lỗi khi từ chối bài: $e');
    }
  }

  Future<void> _delete(WardPost post) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa vĩnh viễn bài đăng?'),
        content: const Text('Thao tác này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await WardPostService.deletePost(post.id);
      _showMessage('Đã xóa bài đăng.');
    } catch (e) {
      _showMessage('Lỗi khi xóa bài: $e');
    }
  }

  void _showImage(Uint8List bytes) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Chưa rõ thời gian';
    final d = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Duyệt bài trong phường'),
        centerTitle: true,
      ),
      body: StreamBuilder<List<WardPost>>(
        stream: WardPostService.watchAllPostsForAdmin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Không thể tải danh sách bài đăng: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final allPosts = snapshot.data ?? const <WardPost>[];
          final pendingCount =
              allPosts.where((p) => p.status == WardPostStatus.pending).length;
          final approvedCount =
              allPosts.where((p) => p.status == WardPostStatus.approved).length;
          final rejectedCount =
              allPosts.where((p) => p.status == WardPostStatus.rejected).length;

          final visible = allPosts
              .where((p) => p.status == _statusTab)
              .toList(growable: false);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: WardPostStatus.pending,
                      label: Text('Chờ duyệt ($pendingCount)'),
                    ),
                    ButtonSegment(
                      value: WardPostStatus.approved,
                      label: Text('Đã duyệt ($approvedCount)'),
                    ),
                    ButtonSegment(
                      value: WardPostStatus.rejected,
                      label: Text('Từ chối ($rejectedCount)'),
                    ),
                  ],
                  selected: {_statusTab},
                  onSelectionChanged: (set) {
                    setState(() => _statusTab = set.first);
                  },
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? const Center(
                        child: Text(
                          'Không có bài đăng nào trong mục này.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final post = visible[index];
                          final images = <Uint8List>[];
                          for (final raw in post.imagesBase64) {
                            try {
                              images.add(base64Decode(raw));
                            } catch (_) {}
                          }

                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Chip(
                                        label: Text(post.category),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      if (post.quarter.isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          post.quarter,
                                          style: const TextStyle(
                                            color: Color(0xFF3949AB),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    post.content,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 1.45,
                                    ),
                                  ),
                                  if (images.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      height: 110,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: images.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 8),
                                        itemBuilder: (_, i) => GestureDetector(
                                          onTap: () => _showImage(images[i]),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Image.memory(
                                              images[i],
                                              width: 110,
                                              height: 110,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Text(
                                    'Người đăng: ${post.authorName}'
                                    '${post.contactPhone.isEmpty ? '' : ' • SĐT: ${post.contactPhone}'}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Gửi lúc: ${_formatDate(post.createdAt)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black45,
                                    ),
                                  ),
                                  if (post.reviewNote.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Ghi chú từ chối: ${post.reviewNote}',
                                      style: const TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      if (post.status !=
                                          WardPostStatus.approved)
                                        FilledButton.icon(
                                          onPressed: () => _approve(post),
                                          icon: const Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Duyệt đăng'),
                                        ),
                                      if (post.status !=
                                          WardPostStatus.rejected)
                                        OutlinedButton.icon(
                                          onPressed: () => _reject(post),
                                          icon: const Icon(
                                            Icons.block_rounded,
                                            size: 18,
                                          ),
                                          label: const Text('Từ chối'),
                                        ),
                                      TextButton.icon(
                                        onPressed: () => _delete(post),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.redAccent,
                                        ),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Xóa'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
