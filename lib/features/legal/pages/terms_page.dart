import 'package:flutter/material.dart';
import 'package:okshort/core/theme/app_colors.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text(
          'Điều Khoản Sử Dụng',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: _TermsContent(),
      ),
    );
  }
}

class _TermsContent extends StatelessWidget {
  const _TermsContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLastUpdated(),
        const SizedBox(height: 20),
        _buildIntro(),
        const SizedBox(height: 24),
        _buildSection(
          '1. Chấp Nhận Điều Khoản',
          [
            _buildParagraph(
              'Bằng cách tải xuống, cài đặt hoặc sử dụng ứng dụng ShortMax, bạn xác nhận đã đọc, hiểu và đồng ý bị ràng buộc bởi các Điều khoản Sử dụng này. Nếu bạn không đồng ý với bất kỳ điều khoản nào, vui lòng không sử dụng ứng dụng.',
            ),
          ],
        ),
        _buildSection(
          '2. Mô Tả Dịch Vụ',
          [
            _buildParagraph(
              'ShortMax là nền tảng xem phim trực tuyến cho phép người dùng truy cập, xem và khám phá các bộ phim, phim ngắn. Chúng tôi có quyền thay đổi, tạm dừng hoặc ngừng bất kỳ tính năng nào của dịch vụ mà không cần thông báo trước.',
            ),
          ],
        ),
        _buildSection(
          '3. Tài Khoản Người Dùng',
          [
            _buildParagraph(
              'Để sử dụng đầy đủ tính năng, bạn cần tạo tài khoản. Bạn có trách nhiệm:',
            ),
            _buildBullet(
              'Cung cấp thông tin chính xác, đầy đủ và cập nhật khi đăng ký.',
            ),
            _buildBullet(
              'Bảo mật mật khẩu và thông tin đăng nhập của bạn.',
            ),
            _buildBullet(
              'Thông báo ngay cho chúng tôi nếu phát hiện truy cập trái phép vào tài khoản.',
            ),
            _buildBullet(
              'Chịu trách nhiệm về tất cả hoạt động diễn ra dưới tài khoản của bạn.',
            ),
            _buildParagraph(
              'Chúng tôi có quyền tạm dừng hoặc xóa tài khoản vi phạm Điều khoản này.',
            ),
          ],
        ),
        _buildSection(
          '4. Quy Tắc Sử Dụng',
          [
            _buildParagraph('Bạn đồng ý KHÔNG thực hiện các hành vi sau:'),
            _buildBullet(
              'Sao chép, phân phối, sửa đổi hoặc khai thác thương mại bất kỳ nội dung nào trên ứng dụng.',
            ),
            _buildBullet(
              'Sử dụng ứng dụng cho mục đích bất hợp pháp hoặc vi phạm quyền sở hữu trí tuệ.',
            ),
            _buildBullet(
              'Cố gắng hack, phá vỡ hoặc làm suy yếu bảo mật của hệ thống.',
            ),
            _buildBullet(
              'Sử dụng phần mềm tự động (bot, scraper) để truy cập hoặc thu thập dữ liệu.',
            ),
            _buildBullet(
              'Đăng tải hoặc chia sẻ nội dung gây hại, tục tĩu, phân biệt đối xử hoặc vi phạm pháp luật.',
            ),
            _buildBullet(
              'Mạo danh cá nhân, tổ chức hoặc cố ý gây nhầm lẫn về danh tính.',
            ),
          ],
        ),
        _buildSection(
          '5. Quyền Sở Hữu Trí Tuệ',
          [
            _buildParagraph(
              'Toàn bộ nội dung trong ứng dụng — bao gồm phim, hình ảnh, văn bản, biểu tượng, giao diện — là tài sản của ShortMax hoặc các đối tác cấp phép, được bảo vệ bởi luật bản quyền và các luật sở hữu trí tuệ khác.',
            ),
            _buildParagraph(
              'Bạn được cấp phép giới hạn, không độc quyền, không thể chuyển nhượng để sử dụng ứng dụng cho mục đích cá nhân, phi thương mại.',
            ),
          ],
        ),
        _buildSection(
          '6. Nội Dung Của Người Dùng',
          [
            _buildParagraph(
              'Nếu ứng dụng cho phép bạn đăng tải nội dung (bình luận, đánh giá...), bạn cấp cho chúng tôi quyền sử dụng nội dung đó trên nền tảng. Bạn chịu trách nhiệm về mọi nội dung bạn đăng tải và đảm bảo không vi phạm quyền của bên thứ ba.',
            ),
          ],
        ),
        _buildSection(
          '7. Miễn Trừ Trách Nhiệm',
          [
            _buildParagraph(
              'Dịch vụ được cung cấp "nguyên trạng" (as-is) không kèm bảo đảm dưới bất kỳ hình thức nào, rõ ràng hay ngụ ý. Chúng tôi không đảm bảo dịch vụ luôn hoạt động liên tục, không có lỗi hoặc đáp ứng mọi yêu cầu cụ thể của bạn.',
            ),
            _buildParagraph(
              'Trong phạm vi pháp luật cho phép, chúng tôi không chịu trách nhiệm về bất kỳ thiệt hại trực tiếp, gián tiếp, ngẫu nhiên hoặc hậu quả nào phát sinh từ việc sử dụng hoặc không thể sử dụng dịch vụ.',
            ),
          ],
        ),
        _buildSection(
          '8. Dịch Vụ Của Bên Thứ Ba',
          [
            _buildParagraph(
              'Ứng dụng có thể chứa liên kết hoặc tích hợp dịch vụ của bên thứ ba. Chúng tôi không kiểm soát và không chịu trách nhiệm về nội dung, chính sách bảo mật hoặc hoạt động của các dịch vụ đó.',
            ),
          ],
        ),
        _buildSection(
          '9. Chấm Dứt',
          [
            _buildParagraph(
              'Bạn có thể ngừng sử dụng ứng dụng bất cứ lúc nào bằng cách xóa ứng dụng. Chúng tôi có quyền chấm dứt hoặc đình chỉ quyền truy cập của bạn nếu bạn vi phạm các Điều khoản này.',
            ),
          ],
        ),
        _buildSection(
          '10. Thay Đổi Điều Khoản',
          [
            _buildParagraph(
              'Chúng tôi có thể cập nhật Điều khoản này theo thời gian. Phiên bản mới nhất luôn được đăng trong ứng dụng. Việc tiếp tục sử dụng ứng dụng sau khi có thay đổi đồng nghĩa với việc bạn chấp thuận Điều khoản mới.',
            ),
          ],
        ),
        _buildSection(
          '11. Luật Điều Chỉnh',
          [
            _buildParagraph(
              'Các Điều khoản này được điều chỉnh theo pháp luật Việt Nam. Mọi tranh chấp phát sinh sẽ được giải quyết tại tòa án có thẩm quyền tại Việt Nam.',
            ),
          ],
        ),
        _buildSection(
          '12. Liên Hệ',
          [
            _buildParagraph(
              'Nếu bạn có câu hỏi về các Điều khoản này, vui lòng liên hệ:',
            ),
            _buildBullet('Email: support@shortmax.app'),
            _buildBullet('Thời gian phản hồi: trong vòng 3–5 ngày làm việc.'),
          ],
        ),
        const SizedBox(height: 24),
        _buildFooter(),
      ],
    );
  }

  Widget _buildLastUpdated() {
    return const Text(
      'Cập nhật lần cuối: 21 tháng 4, 2026',
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Điều khoản sử dụng dịch vụ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chào mừng bạn đến với ShortMax! Vui lòng đọc kỹ các Điều khoản Sử dụng dưới đây trước khi sử dụng ứng dụng. Các điều khoản này tạo thành thỏa thuận pháp lý giữa bạn và ShortMax.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: CircleAvatar(
              radius: 2.5,
              backgroundColor: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Center(
      child: Text(
        '© 2026 ShortMax. Bảo lưu mọi quyền.',
        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
      ),
    );
  }
}
