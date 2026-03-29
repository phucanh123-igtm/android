import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/main.dart';

void main() {
  testWidgets('Interest App smoke test', (WidgetTester tester) async {
    // 1. Khởi chạy ứng dụng với tên lớp đúng là InterestApp
    await tester.pumpWidget(const InterestApp());

    // 2. Kiểm tra xem tiêu đề có hiển thị đúng không
    expect(find.text('Máy tính lãi suất'), findsOneWidget);
    
    // 3. Kiểm tra xem nút bấm có tồn tại không
    expect(find.text('Tính toán'), findsOneWidget);
  });
}
