import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math'; // Thư viện dùng để tính toán các hàm toán học như log
import 'package:intl/intl.dart'; // Thư viện dùng để định dạng số và tiền tệ (1.000.000)

void main() {
  runApp(const InterestApp());
}

class InterestApp extends StatelessWidget {
  const InterestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Máy tính lãi suất',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0061A4)),
      ),
      home: const InterestScreen(),
    );
  }
}

class InterestScreen extends StatefulWidget {
  const InterestScreen({super.key});

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen> {
  final tecAmount = TextEditingController();
  final tecInterest = TextEditingController();
  String resultText = "Vui lòng nhập thông tin tính toán";
  bool showResult = false;

  // PHẦN THỰC HIỆN: Xử lý logic tính toán và kiểm tra dữ liệu đầu vào
  void _calculate() {
    // Lấy dữ liệu từ ô nhập và loại bỏ dấu chấm phân cách hàng nghìn trước khi tính
    String amountText = tecAmount.text.replaceAll('.', '');
    String interestText = tecInterest.text;

    // BƯỚC 6: Kiểm tra điều kiện lỗi (Validation) - Đảm bảo các trường không bị trống
    if (amountText.isEmpty || interestText.isEmpty) {
      setState(() {
        resultText = "⚠️ Vui lòng nhập đầy đủ số tiền và lãi suất";
        showResult = false;
      });
      return;
    }

    try {
      double? P = double.tryParse(amountText);
      double? rValue = double.tryParse(interestText);

      if (P == null || rValue == null) {
        setState(() {
          resultText = "⚠️ Dữ liệu nhập không hợp lệ";
          showResult = false;
        });
        return;
      }

      double r = rValue / 100; // Đổi lãi suất từ % sang số thập phân để tính toán

      if (r <= 0) {
        setState(() {
          resultText = "⚠️ Lãi suất phải lớn hơn 0";
          showResult = false;
        });
        return;
      }

      // BƯỚC 4: Áp dụng công thức lãi kép toán học
      // Công thức: P*(1+r)^n = 2P  => n = log(2) / log(1 + r)
      double nMonths = log(2) / log(1 + r); // n là số tháng cần thiết
      double nYears = nMonths / 12; // Quy đổi ra số năm

      // Cập nhật trạng thái để hiển thị kết quả lên giao diện
      setState(() {
        showResult = true;
        resultText = "Với số tiền ${tecAmount.text} VNĐ:\n"
            "Bạn cần khoảng ${nYears.toStringAsFixed(1)} năm\n"
            "(${nMonths.toStringAsFixed(0)} tháng) để tiền tăng gấp đôi.";
      });
    } catch (e) {
      setState(() {
        resultText = "⚠️ Đã xảy ra lỗi khi tính toán";
        showResult = false;
      });
    }
  }

  // BƯỚC 2: Thiết kế giao diện chính (UI Design)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // Màu nền dịu mắt theo phong cách hiện đại
      appBar: AppBar(
        title: const Text("Máy tính lãi suất", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 2, // Tạo bóng đổ nhẹ cho thanh AppBar
      ),
      drawer: _buildDrawer(), // Thiết kế Menu (Drawer) bên trái
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Thiết kế khối Card chứa các trường nhập liệu
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20), // Bo góc Card hiện đại
                boxShadow: [
                  // Đổ bóng mềm mại giúp giao diện có chiều sâu (Soft UI)
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("Số tiền muốn đầu tư"),
                  TextField(
                    controller: tecAmount,
                    keyboardType: TextInputType.number,
                    // BƯỚC 3: Tính năng nhập liệu thông minh (Tự động thêm dấu chấm hàng nghìn)
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                    decoration: const InputDecoration(
                      suffixText: "VNĐ",
                      border: InputBorder.none,
                      filled: true,
                      fillColor: Color(0xFFF8FAFC),
                    ),
                  ),
                  const Divider(height: 30),
                  _buildLabel("Lãi suất mỗi tháng (%)"),
                  TextField(
                    controller: tecInterest,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      suffixText: "%",
                      border: InputBorder.none,
                      filled: true,
                      fillColor: Color(0xFFF8FAFC),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _calculate,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 55),
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("TÍNH TOÁN NGAY", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // Khung hiển thị kết quả với hiệu ứng mượt mà
            AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: 1.0,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: showResult ? Colors.blue.shade50 : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: showResult ? Colors.blue.shade200 : Colors.transparent),
                ),
                child: Column(
                  children: [
                    Icon(Icons.auto_graph, color: showResult ? Colors.blue : Colors.grey, size: 30),
                    const SizedBox(height: 10),
                    Text(
                      resultText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: showResult ? FontWeight.bold : FontWeight.normal,
                        color: showResult ? Colors.blue.shade900 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)),
    );
  }

  // BƯỚC 5: Thiết kế Menu chức năng (Navigation Drawer)
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            // Hiển thị thông tin sinh viên thực hiện báo cáo
            accountName: const Text("Tạ Phúc Ánh", style: TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: const Text("20220249@eaut.edu.vn"),
            currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, size: 45)),
            decoration: BoxDecoration(color: Colors.blue.shade700),
          ),
          _buildMenuItem(Icons.info_outline, "Giới thiệu ứng dụng", "App tính toán lãi suất giúp lập kế hoạch tài chính."),
          _buildMenuItem(Icons.contact_mail_outlined, "Thông tin liên hệ", "Họ và tên: Tạ Phúc Ánh\nMã SV: 20220249\nEmail: 20220249@eaut.edu.vn"),
          _buildMenuItem(Icons.link, "Website cá nhân", "https://github.com/phuca"),
        ],
      ),
    );
  }

  // Hàm tạo mục Menu có chức năng hiển thị cửa sổ Dialog thông báo
  Widget _buildMenuItem(IconData icon, String title, String content) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Đóng Menu trước khi hiện Dialog
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Đóng"))],
          ),
        );
      },
    );
  }
}

// Lớp bổ trợ để tự động định dạng số tiền có dấu chấm phân cách hàng nghìn (Ví dụ: 1.000.000)
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) return newValue;

    // Loại bỏ mọi ký tự không phải số
    String cleanText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanText.isEmpty) return newValue.copyWith(text: '');

    double value = double.parse(cleanText);
    // Sử dụng NumberFormat chuẩn quốc tế nhưng thay dấu phẩy bằng dấu chấm cho chuẩn Việt Nam
    final formatter = NumberFormat("#,###", "pt_BR");
    String newText = formatter.format(value).replaceAll(',', '.');

    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
