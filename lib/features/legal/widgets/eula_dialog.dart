import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:okshort/core/services/eula_service.dart';
import 'package:okshort/core/theme/app_colors.dart';
import 'package:okshort/features/legal/pages/privacy_policy_page.dart';
import 'package:okshort/features/legal/pages/terms_page.dart';

/// Shows the EULA bottom sheet on first launch.
/// The sheet is non-dismissible — user must tap "Đồng ý & Tiếp tục".
Future<void> showEulaIfNeeded(BuildContext context) async {
  final accepted = await EulaService.isAccepted();
  if (accepted) return;
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _EulaSheet(),
  );
}

class _EulaSheet extends StatefulWidget {
  const _EulaSheet();

  @override
  State<_EulaSheet> createState() => _EulaSheetState();
}

class _EulaSheetState extends State<_EulaSheet> {
  bool _scrolledToBottom = false;
  bool _accepting = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrolledToBottom) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 60) {
      setState(() => _scrolledToBottom = true);
    }
  }

  Future<void> _accept() async {
    setState(() => _accepting = true);
    await EulaService.markAccepted();
    if (mounted) Navigator.of(context).pop();
  }

  void _openPrivacy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
    );
  }

  void _openTerms() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TermsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.82,
      decoration: const BoxDecoration(
        color: Color(0xFF141414),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHandle(),
          _buildHeader(),
          Expanded(child: _buildScrollableContent()),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Trước khi bạn tiếp tục',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Vui lòng đọc và đồng ý với các điều khoản của chúng tôi để sử dụng ShortMax.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.surfaceVariant, height: 1),
        ],
      ),
    );
  }

  Widget _buildScrollableContent() {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      children: [
        _buildPoint(
          icon: Icons.movie_outlined,
          title: 'Nội dung có bản quyền',
          body:
              'ShortMax cung cấp nội dung phim được cấp phép hợp lệ. Bạn không được sao chép, phân phối hay khai thác thương mại bất kỳ nội dung nào.',
        ),
        _buildPoint(
          icon: Icons.person_outline,
          title: 'Tài khoản cá nhân',
          body:
              'Bạn chịu trách nhiệm bảo mật tài khoản của mình. Một tài khoản chỉ được sử dụng bởi một cá nhân, không chia sẻ cho người khác.',
        ),
        _buildPoint(
          icon: Icons.lock_outline,
          title: 'Bảo mật thông tin',
          body:
              'Chúng tôi thu thập và xử lý dữ liệu của bạn theo Chính sách Bảo mật. Thông tin của bạn không bao giờ bị bán cho bên thứ ba.',
        ),
        _buildPoint(
          icon: Icons.child_care_outlined,
          title: 'Giới hạn độ tuổi',
          body:
              'Ứng dụng dành cho người từ 13 tuổi trở lên. Một số nội dung có thể chỉ phù hợp với người lớn.',
        ),
        _buildPoint(
          icon: Icons.gavel_outlined,
          title: 'Tuân thủ pháp luật',
          body:
              'Bạn đồng ý sử dụng ứng dụng theo đúng quy định pháp luật hiện hành và không sử dụng cho mục đích bất hợp pháp.',
        ),
        const SizedBox(height: 16),
        _buildLegalLinks(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildPoint({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalLinks() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            height: 1.6,
          ),
          children: [
            const TextSpan(
              text: 'Bằng cách nhấn "Đồng ý", bạn xác nhận đã đọc và đồng ý với ',
            ),
            TextSpan(
              text: 'Điều khoản Sử dụng',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary,
              ),
              recognizer: TapGestureRecognizer()..onTap = _openTerms,
            ),
            const TextSpan(text: ' và '),
            TextSpan(
              text: 'Chính sách Bảo mật',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary,
              ),
              recognizer: TapGestureRecognizer()..onTap = _openPrivacy,
            ),
            const TextSpan(text: ' của ShortMax.'),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        border: Border(
          top: BorderSide(color: AppColors.surfaceVariant, width: 0.5),
        ),
      ),
      child: Column(
        children: [
          if (!_scrolledToBottom)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Cuộn xuống để đọc toàn bộ',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _accepting ? null : _accept,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: _accepting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.black),
                      ),
                    )
                  : const Text(
                      'Đồng ý & Tiếp tục',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
