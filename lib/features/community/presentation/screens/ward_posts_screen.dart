import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/config/app_config.dart';
import '../../../../models/ward_info.dart';
import '../../../../models/ward_post.dart';
import '../../../../services/ward_post_moderation_service.dart';
import '../../../../services/ward_post_service.dart';
import '../../../info/presentation/screens/legal_policies_screen.dart';

enum _PostMenuAction { report, hide, blockAuthor }

class WardPostsScreen extends StatefulWidget {
  final bool showAppBar;

  const WardPostsScreen({super.key, this.showAppBar = true});

  @override
  State<WardPostsScreen> createState() => _WardPostsScreenState();
}

class _WardPostsScreenState extends State<WardPostsScreen> {
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedCategory = WardPostCategories.all.first;
  String _selectedQuarter = '';
  String _filterCategory = 'Tất cả';
  final List<_PickedPhoto> _photos = [];
  bool _submitting = false;
  bool _composerExpanded = false;
  bool _showComposerExtras = false;
  ModerationState _moderationState = const ModerationState();

  @override
  void initState() {
    super.initState();
    _loadModerationState();
  }

  Future<void> _loadModerationState() async {
    final loaded = await WardPostModerationService.loadState();
    if (!mounted) return;
    setState(() => _moderationState = loaded);
  }

  @override
  void dispose() {
    _contentController.dispose();
    _phoneController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  void _openTermsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const LegalPoliciesScreen(
          initialSection: LegalSection.ugcTerms,
        ),
      ),
    );
  }

  Future<void> _toggleTerms(bool? value) async {
    final accepted = value ?? false;
    final next = await WardPostModerationService.setAcceptedTerms(accepted);
    if (!mounted) return;
    setState(() => _moderationState = next);
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_photos.length >= WardPostService.maxImagesPerPost) {
      _showMessage(
        'Chỉ được đính kèm tối đa ${WardPostService.maxImagesPerPost} ảnh cho mỗi bài đăng.',
      );
      return;
    }

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 960,
        maxHeight: 960,
        imageQuality: 60,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);
      if (encoded.length > WardPostService.maxSingleImageBase64Length) {
        _showMessage(
          'Ảnh có dung lượng quá lớn. Vui lòng chọn ảnh nhẹ hơn.',
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _photos.add(_PickedPhoto(bytes: bytes, base64Data: encoded));
      });
    } catch (_) {
      _showMessage('Không thể chọn hình ảnh. Vui lòng kiểm tra quyền truy cập.');
    }
  }

  Future<void> _submitPost() async {
    FocusScope.of(context).unfocus();
    final content = _contentController.text.trim();
    if (content.length < 5) {
      _showMessage('Vui lòng nhập nội dung thông tin (ít nhất 5 ký tự).');
      return;
    }
    if (!_moderationState.acceptedTerms) {
      _showMessage(
        'Vui lòng tích đồng ý Quy tắc cộng đồng & Chính sách quyền riêng tư trước khi gửi bài.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await WardPostService.submitPost(
        category: _selectedCategory,
        content: content,
        quarter: _selectedQuarter,
        contactPhone: _phoneController.text.trim(),
        authorName: _authorController.text.trim(),
        imagesBase64: _photos.map((p) => p.base64Data).toList(growable: false),
      );

      if (!mounted) return;
      _contentController.clear();
      _phoneController.clear();
      _authorController.clear();
      setState(() {
        _photos.clear();
        _selectedQuarter = '';
        _composerExpanded = false;
        _showComposerExtras = false;
      });

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF2E7D32),
            size: 44,
          ),
          title: const Text('Đã gửi bài đăng'),
          content: const Text(
            'Thông tin của bạn đã được gửi thành công và đang chờ Quản trị viên duyệt trước khi hiển thị công khai trong phường.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Dữ liệu bài đăng chưa hợp lệ.');
    } catch (_) {
      _showMessage(
        'Chưa thể gửi bài đăng lên máy chủ. Vui lòng kiểm tra kết nối mạng và thử lại.',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _hidePost(WardPost post) async {
    final next = await WardPostModerationService.hidePost(post.id);
    if (!mounted) return;
    setState(() => _moderationState = next);
    _showMessage('Đã ẩn bài viết khỏi bảng tin trên thiết bị của bạn.');
  }

  Future<void> _blockAuthor(WardPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Chặn người đăng này?'),
        content: Text(
          'Toàn bộ bài viết từ "${post.authorName}" sẽ bị ẩn khỏi bảng tin trên thiết bị của bạn. Bạn có thể khôi phục bất cứ lúc nào.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Chặn người đăng'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final next = await WardPostModerationService.blockAuthor(post);
    if (!mounted) return;
    setState(() => _moderationState = next);
    _showMessage('Đã chặn "${post.authorName}" và ẩn các bài viết liên quan.');
  }

  Future<void> _reportPost(WardPost post) async {
    String selectedReason = WardPostModerationService.reportReasons.first;
    final noteController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Báo cáo vi phạm / Yêu cầu gỡ'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Chọn lý do báo cáo bài viết này:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...WardPostModerationService.reportReasons.map((reason) {
                      final isSelected = selectedReason == reason;
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () =>
                            setDialogState(() => selectedReason = reason),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 7,
                            horizontal: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_off_rounded,
                                size: 20,
                                color: isSelected
                                    ? const Color(0xFF1565C0)
                                    : Colors.black45,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  reason,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      maxLength: 300,
                      decoration: const InputDecoration(
                        labelText: 'Ghi chú thêm (tùy chọn)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Gửi báo cáo & Ẩn bài'),
                ),
              ],
            );
          },
        );
      },
    );

    final details = noteController.text.trim();
    noteController.dispose();
    if (confirmed != true) return;

    final next = await WardPostModerationService.reportPost(
      post: post,
      reason: selectedReason,
      details: details,
    );
    if (!mounted) return;
    setState(() => _moderationState = next);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.flag_circle_rounded,
          color: Color(0xFF1565C0),
          size: 42,
        ),
        title: const Text('Đã ghi nhận báo cáo'),
        content: const Text(
          'Bài viết đã được ẩn ngay trên thiết bị của bạn và chuyển tới Quản trị viên để kiểm tra, gỡ bỏ trong vòng 24 giờ.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final uri = Uri(
                scheme: 'mailto',
                path: AppConfig.supportEmail,
                queryParameters: {
                  'subject': '[Báo cáo bài đăng] Mã ${post.id}',
                  'body':
                      'Lý do: $selectedReason\nChi tiết: $details\nNgười đăng: ${post.authorName}\nNội dung: ${post.content}',
                },
              );
              try {
                await launchUrl(uri);
              } catch (_) {}
            },
            child: const Text('Gửi thêm qua Email'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreHiddenAndBlocked() async {
    final next = await WardPostModerationService.clearHiddenAndBlocked();
    if (!mounted) return;
    setState(() => _moderationState = next);
    _showMessage('Đã khôi phục danh sách bài ẩn và người đăng bị chặn.');
  }

  Future<void> _callPhone(String phone) async {
    final normalized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (normalized.isEmpty) return;
    try {
      final opened = await launchUrl(
        Uri(scheme: 'tel', path: normalized),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        _showMessage('Không thể mở trình gọi điện.');
      }
    } catch (_) {
      _showMessage('Không thể mở trình gọi điện.');
    }
  }

  void _showImagePreview(Uint8List bytes) {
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
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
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

  @override
  Widget build(BuildContext context) {
    final filterOptions = ['Tất cả', ...WardPostCategories.all];
    final hiddenCount = _moderationState.hiddenPostIds.length;
    final blockedCount = _moderationState.blockedAuthorKeys.length;

    final body = ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Thanh ngang nhỏ: bấm vào mới bung ô đăng thông tin kèm hình ảnh
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _composerExpanded
                  ? const Color(0xFF1976D2).withValues(alpha: 0.35)
                  : Colors.black.withValues(alpha: 0.06),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(
                  () => _composerExpanded = !_composerExpanded,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFFE3F2FD),
                        child: Icon(
                          Icons.add_comment_rounded,
                          color: Color(0xFF1976D2),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Đăng thông tin trong phường',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Chạm để mở ô nhập tin (phòng trọ, bán nhà...) & ảnh',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.2,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _composerExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF1976D2),
                      ),
                    ],
                  ),
                ),
              ),
              if (_composerExpanded) ...[
                const Divider(height: 1, indent: 14, endIndent: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: WardPostCategories.all.map((category) {
                            final selected = _selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: selected,
                                onSelected: (_) {
                                  setState(() => _selectedCategory = category);
                                },
                              ),
                            );
                          }).toList(growable: false),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _contentController,
                        minLines: 3,
                        maxLines: 6,
                        maxLength: 2000,
                        decoration: InputDecoration(
                          hintText:
                              'Nhập nội dung cần đăng...\nVD: Cho thuê phòng trọ sạch đẹp gần Kha Vạn Cân, giá 2,5 triệu/tháng...',
                          filled: true,
                          fillColor: const Color(0xFFF6F8FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Colors.black.withValues(alpha: 0.06),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF1976D2),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(
                          () => _showComposerExtras = !_showComposerExtras,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                _showComposerExtras
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.add_circle_outline_rounded,
                                size: 19,
                                color: const Color(0xFF1976D2),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _showComposerExtras
                                      ? 'Ẩn thông tin liên hệ & khu phố'
                                      : 'Thêm SĐT liên hệ, tên người đăng, khu phố (tùy chọn)',
                                  style: const TextStyle(
                                    color: Color(0xFF1976D2),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_showComposerExtras) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _authorController,
                                maxLength: 80,
                                decoration: InputDecoration(
                                  labelText: 'Tên người đăng',
                                  counterText: '',
                                  filled: true,
                                  fillColor: const Color(0xFFF6F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                maxLength: 30,
                                decoration: InputDecoration(
                                  labelText: 'SĐT liên hệ',
                                  counterText: '',
                                  filled: true,
                                  fillColor: const Color(0xFFF6F8FC),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedQuarter,
                          decoration: InputDecoration(
                            labelText: 'Khu vực (Khu phố)',
                            filled: true,
                            fillColor: const Color(0xFFF6F8FC),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text('Toàn phường Linh Xuân'),
                            ),
                            ...WardInfoData.mergers.map(
                              (m) => DropdownMenuItem(
                                value: m.newName,
                                child: Text(m.newName),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() => _selectedQuarter = value ?? '');
                          },
                        ),
                      ],
                      if (_photos.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 86,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _photos.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final photo = _photos[index];
                              return Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () => _showImagePreview(photo.bytes),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.memory(
                                        photo.bytes,
                                        width: 86,
                                        height: 86,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 2,
                                    top: 2,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _photos.removeAt(index),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.black87,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      // Checkbox bắt buộc theo chính sách UGC của Google Play
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F8FC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 28,
                              height: 28,
                              child: Checkbox(
                                value: _moderationState.acceptedTerms,
                                onChanged: _toggleTerms,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () => _toggleTerms(
                                      !_moderationState.acceptedTerms,
                                    ),
                                    child: const Text(
                                      'Tôi đồng ý với Quy tắc cộng đồng & Chính sách quyền riêng tư; cam kết không đăng nội dung sai sự thật, lừa đảo, phản cảm hoặc xúc phạm.',
                                      style: TextStyle(
                                        fontSize: 12.4,
                                        height: 1.38,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  GestureDetector(
                                    onTap: _openTermsScreen,
                                    child: const Text(
                                      'Xem Quy tắc cộng đồng & Chính sách bảo mật →',
                                      style: TextStyle(
                                        fontSize: 12.2,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1565C0),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: _submitting
                                ? null
                                : () => _pickImage(ImageSource.gallery),
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 19,
                            ),
                            label: Text(
                              'Ảnh (${_photos.length}/${WardPostService.maxImagesPerPost})',
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.outlined(
                            tooltip: 'Chụp ảnh',
                            onPressed: _submitting
                                ? null
                                : () => _pickImage(ImageSource.camera),
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          FilledButton.icon(
                            onPressed: _submitting ? null : _submitPost,
                            icon: _submitting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded, size: 18),
                            label: Text(
                              _submitting ? 'Đang gửi...' : 'Gửi duyệt',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Lưu ý: Bài đăng sẽ được Quản trị viên kiểm duyệt trước khi hiển thị công khai.',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Bảng tin đã duyệt',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton.icon(
              onPressed: _openTermsScreen,
              icon: const Icon(Icons.shield_outlined, size: 17),
              label: const Text('Quy tắc'),
            ),
          ],
        ),
        if (hiddenCount > 0 || blockedCount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.visibility_off_outlined,
                    size: 16,
                    color: Color(0xFF1565C0),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đã ẩn $hiddenCount bài • chặn $blockedCount người đăng',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF0D47A1),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _restoreHiddenAndBlocked,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Khôi phục'),
                  ),
                ],
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filterOptions.map((cat) {
              final selected = _filterCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _filterCategory = cat),
                ),
              );
            }).toList(growable: false),
          ),
        ),
        const SizedBox(height: 12),

        StreamBuilder<List<WardPost>>(
          stream: WardPostService.watchApprovedPosts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 36),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 42,
                      color: Colors.black38,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Chưa thể tải bảng tin lúc này.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Vui lòng kiểm tra kết nối mạng và thử lại.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
              );
            }

            final allPosts = (snapshot.data ?? const <WardPost>[])
                .where(
                  (p) =>
                      WardPostModerationService.isVisible(p, _moderationState),
                )
                .toList(growable: false);
            final filtered = _filterCategory == 'Tất cả'
                ? allPosts
                : allPosts
                    .where((p) => p.category == _filterCategory)
                    .toList(growable: false);

            if (filtered.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.forum_outlined,
                      size: 48,
                      color: Colors.black26,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Chưa có bài đăng nào được hiển thị',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Hãy nhập thông tin ở ô phía trên để chia sẻ cho người dân trong phường Linh Xuân.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, height: 1.4),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: filtered
                  .map(
                    (post) => _WardPostCard(
                      post: post,
                      onCallPhone: post.contactPhone.isEmpty
                          ? null
                          : () => _callPhone(post.contactPhone),
                      onTapImage: _showImagePreview,
                      onReport: () => _reportPost(post),
                      onHide: () => _hidePost(post),
                      onBlockAuthor: () => _blockAuthor(post),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        ),
      ],
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông tin trong phường'),
        centerTitle: true,
      ),
      body: body,
    );
  }
}

class _PickedPhoto {
  final Uint8List bytes;
  final String base64Data;

  const _PickedPhoto({required this.bytes, required this.base64Data});
}

class _WardPostCard extends StatelessWidget {
  final WardPost post;
  final VoidCallback? onCallPhone;
  final ValueChanged<Uint8List> onTapImage;
  final VoidCallback onReport;
  final VoidCallback onHide;
  final VoidCallback onBlockAuthor;

  const _WardPostCard({
    required this.post,
    required this.onCallPhone,
    required this.onTapImage,
    required this.onReport,
    required this.onHide,
    required this.onBlockAuthor,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Vừa xong';
    final d = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} • ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final decodedImages = <Uint8List>[];
    for (final raw in post.imagesBase64) {
      try {
        decodedImages.add(base64Decode(raw));
      } catch (_) {}
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        post.category,
                        style: const TextStyle(
                          color: Color(0xFF1565C0),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (post.quarter.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8EAF6),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          post.quarter,
                          style: const TextStyle(
                            color: Color(0xFF3949AB),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              PopupMenuButton<_PostMenuAction>(
                tooltip: 'Báo cáo hoặc chặn',
                icon: const Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: Colors.black54,
                ),
                onSelected: (action) {
                  switch (action) {
                    case _PostMenuAction.report:
                      onReport();
                    case _PostMenuAction.hide:
                      onHide();
                    case _PostMenuAction.blockAuthor:
                      onBlockAuthor();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _PostMenuAction.report,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.flag_outlined,
                        color: Color(0xFFD32F2F),
                      ),
                      title: Text('Báo cáo vi phạm / Yêu cầu gỡ'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _PostMenuAction.hide,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.visibility_off_outlined),
                      title: Text('Ẩn bài viết này'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _PostMenuAction.blockAuthor,
                    child: ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.person_off_outlined,
                        color: Colors.redAccent,
                      ),
                      title: Text('Chặn người đăng này'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Text(
              post.content,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          ),
          if (decodedImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: decodedImages.length == 1 ? 200 : 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: decodedImages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final bytes = decodedImages[index];
                  return GestureDetector(
                    onTap: () => onTapImage(bytes),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(
                        bytes,
                        width: decodedImages.length == 1 ? 280 : 160,
                        height: decodedImages.length == 1 ? 200 : 140,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(post.createdAt),
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onReport,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.black54,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.flag_outlined, size: 16),
                label: const Text('Báo cáo', style: TextStyle(fontSize: 12.5)),
              ),
              if (onCallPhone != null) ...[
                const SizedBox(width: 4),
                FilledButton.tonalIcon(
                  onPressed: onCallPhone,
                  icon: const Icon(Icons.phone_rounded, size: 17),
                  label: Text(post.contactPhone),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
