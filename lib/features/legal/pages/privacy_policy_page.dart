import 'package:flutter/material.dart';
import 'package:okshort/core/theme/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: Colors.white,
        title: const Text(
          'Chính Sách Bảo Mật',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: _PolicyContent(),
      ),
    );
  }
}

class _PolicyContent extends StatelessWidget {
  const _PolicyContent();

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
          '1. Thông Tin Chúng Tôi Thu Thập',
          [
            _buildParagraph(
              'Chúng tôi có thể thu thập các loại thông tin sau khi bạn sử dụng ứng dụng ShortMax:',
            ),
            _buildBullet(
              'Thông tin tài khoản: tên đăng nhập, địa chỉ email, họ và tên bạn cung cấp khi đăng ký.',
            ),
            _buildBullet(
              'Dữ liệu sử dụng: phim bạn đã xem, lịch sử xem, danh sách yêu thích, tiến trình xem.',
            ),
            _buildBullet(
              'Thông tin thiết bị: loại thiết bị, hệ điều hành, mã nhận dạng thiết bị, địa chỉ IP.',
            ),
            _buildBullet(
              'Dữ liệu phân tích: tương tác với ứng dụng nhằm cải thiện trải nghiệm người dùng.',
            ),
          ],
        ),
        _buildSection(
          '2. Cách Chúng Tôi Sử Dụng Thông Tin',
          [
            _buildParagraph(
              'Thông tin thu thập được sử dụng cho các mục đích sau:',
            ),
            _buildBullet('Cung cấp và duy trì dịch vụ ứng dụng.'),
            _buildBullet(
              'Cá nhân hóa nội dung và đề xuất phim phù hợp với sở thích của bạn.',
            ),
            _buildBullet(
              'Gửi thông báo liên quan đến tài khoản hoặc cập nhật dịch vụ (nếu bạn đã cho phép).',
            ),
            _buildBullet(
              'Phân tích hành vi sử dụng để cải thiện tính năng và hiệu suất ứng dụng.',
            ),
            _buildBullet(
              'Ngăn chặn gian lận, lạm dụng và đảm bảo an toàn cho người dùng.',
            ),
          ],
        ),
        _buildSection(
          '3. Chia Sẻ Thông Tin Với Bên Thứ Ba',
          [
            _buildParagraph(
              'Chúng tôi không bán, trao đổi hoặc chuyển giao thông tin cá nhân của bạn cho bên thứ ba, ngoại trừ:',
            ),
            _buildBullet(
              'Nhà cung cấp dịch vụ hỗ trợ vận hành ứng dụng (hosting, phân tích, xử lý thanh toán) và họ có nghĩa vụ bảo mật thông tin theo hợp đồng.',
            ),
            _buildBullet(
              'Khi có yêu cầu pháp lý từ cơ quan nhà nước có thẩm quyền.',
            ),
            _buildBullet(
              'Để bảo vệ quyền lợi, tài sản hoặc sự an toàn của chúng tôi, người dùng hoặc công chúng.',
            ),
          ],
        ),
        _buildSection(
          '4. Bảo Mật Thông Tin',
          [
            _buildParagraph(
              'Chúng tôi áp dụng các biện pháp bảo mật kỹ thuật và tổ chức phù hợp để bảo vệ thông tin của bạn khỏi truy cập trái phép, mất mát hoặc tiết lộ. Tuy nhiên, không có phương pháp truyền tải qua Internet nào là hoàn toàn an toàn 100%.',
            ),
            _buildParagraph(
              'Mật khẩu của bạn được mã hóa và chúng tôi không lưu trữ mật khẩu dưới dạng văn bản thuần.',
            ),
          ],
        ),
        _buildSection(
          '5. Lưu Trữ Dữ Liệu',
          [
            _buildParagraph(
              'Thông tin của bạn được lưu trữ trên máy chủ bảo mật. Chúng tôi giữ dữ liệu cá nhân trong thời gian tài khoản của bạn còn hoạt động hoặc khi cần thiết để cung cấp dịch vụ.',
            ),
            _buildParagraph(
              'Khi bạn yêu cầu xóa tài khoản, chúng tôi sẽ xóa hoặc ẩn danh hóa thông tin của bạn trong vòng 30 ngày, trừ khi pháp luật yêu cầu lưu trữ lâu hơn.',
            ),
          ],
        ),
        _buildSection(
          '6. Quyền Của Bạn',
          [
            _buildParagraph(
              'Bạn có quyền đối với dữ liệu cá nhân của mình, bao gồm:',
            ),
            _buildBullet(
              'Quyền truy cập: yêu cầu bản sao thông tin chúng tôi lưu trữ về bạn.',
            ),
            _buildBullet(
              'Quyền chỉnh sửa: cập nhật thông tin không chính xác hoặc chưa đầy đủ.',
            ),
            _buildBullet(
              'Quyền xóa: yêu cầu xóa dữ liệu cá nhân của bạn (trừ khi pháp luật yêu cầu lưu giữ).',
            ),
            _buildBullet(
              'Quyền phản đối: từ chối một số loại xử lý dữ liệu nhất định.',
            ),
            _buildBullet(
              'Quyền di chuyển dữ liệu: nhận dữ liệu của bạn ở định dạng có thể đọc được bằng máy.',
            ),
          ],
        ),
        _buildSection(
          '7. Cookie Và Công Nghệ Theo Dõi',
          [
            _buildParagraph(
              'Ứng dụng có thể sử dụng các công nghệ lưu trữ cục bộ (local storage, SharedPreferences) để lưu cài đặt và trạng thái phiên của bạn. Chúng tôi cũng sử dụng các công cụ phân tích để hiểu cách người dùng tương tác với ứng dụng.',
            ),
          ],
        ),
        _buildSection(
          '8. Trẻ Em',
          [
            _buildParagraph(
              'Ứng dụng không dành cho trẻ em dưới 13 tuổi (hoặc độ tuổi quy định tại quốc gia của bạn). Chúng tôi không cố ý thu thập thông tin từ trẻ em. Nếu phát hiện ra điều này, chúng tôi sẽ xóa thông tin đó ngay lập tức.',
            ),
          ],
        ),
        _buildSection(
          '9. Thay Đổi Chính Sách',
          [
            _buildParagraph(
              'Chúng tôi có thể cập nhật Chính sách Bảo mật này theo thời gian. Mọi thay đổi quan trọng sẽ được thông báo qua ứng dụng hoặc email. Việc tiếp tục sử dụng ứng dụng sau khi thay đổi đồng nghĩa với việc bạn chấp thuận chính sách mới.',
            ),
          ],
        ),
        _buildSection(
          '10. Liên Hệ',
          [
            _buildParagraph(
              'Nếu bạn có bất kỳ câu hỏi nào về Chính sách Bảo mật này, vui lòng liên hệ chúng tôi:',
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
    return Text(
      'Cập nhật lần cuối: 21 tháng 4, 2026',
      style: const TextStyle(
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
            'Cam kết bảo vệ quyền riêng tư',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ShortMax ("chúng tôi", "ứng dụng") cam kết bảo vệ thông tin cá nhân của bạn. Chính sách này giải thích cách chúng tôi thu thập, sử dụng và bảo vệ dữ liệu khi bạn sử dụng ứng dụng ShortMax.',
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
    return Center(
      child: Text(
        '© 2026 ShortMax. Bảo lưu mọi quyền.',
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
        ),
      ),
    );
  }
}
