import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../constants/app_colors.dart'; // Import file màu Neon

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int touchedIndex = -1;// index của các miếng bánh bắt đầu từ 0, 1, 2. -1 là không chọn miếng nào

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Transaction>('moneyBox'); 

    return Scaffold(
      backgroundColor: AppColors.backgroundColor, // Nền đen
      appBar: AppBar(
        title: const Text('Thống kê tài chính', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent, 
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(), // Lắng nghe thay đổi trong hộp dữ liệu
        builder: (context, Box<Transaction> box, _) {
          double totalExpense = 0;
          double totalIncome = 0;

          final transactions = box.values.toList(); // lấy tất cả giao dịch cộng dồn riêng thu, chi
          for (var item in transactions) { 
            if (item.isExpense) { 
              totalExpense += item.amount;
            } else {
              totalIncome += item.amount;
            }
          }
          
          double total = totalExpense + totalIncome; // Tổng cộng làm mẫu tính %
          double balance = totalIncome - totalExpense;// Số dư

          if (total == 0) { // Nếu không có dữ liệu 
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pie_chart_outline, size: 80, color: Colors.grey[800]), 
                  const SizedBox(height: 10),
                  Text('Chưa có dữ liệu!', style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            );
          }

          return SingleChildScrollView( 
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  //  BIỂU ĐỒ TRÒN 
                  SizedBox(
                    height: 300,
                    child: Stack(
                      children: [
                        PieChart( 
                          PieChartData(
                            pieTouchData: PieTouchData( // Xử lý chạm vào biểu đồ
                              touchCallback: (FlTouchEvent event, pieTouchResponse) {  
                                setState(() { 
                                  if (!event.isInterestedForInteractions || // nếu chỉ lướt qua
                                      pieTouchResponse == null || // hoặc không chạm vào biểu đồ 
                                      pieTouchResponse.touchedSection == null) { // chạm vào ở giữa lổ
                                    touchedIndex = -1; //  reset coi như không chọn miếng nào cả (-1) trở về trạng thái bth 
                                    return;
                                  }
                                  touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex; // lấy index miếng được chạm
                                  // biến thay đổi setstate để vẽ lại với miếng được chọn
                                });
                              },
                            ),  
                            borderData: FlBorderData(show: false), // ẩn viền ngoài 
                            sectionsSpace: 0, // khoảng cách giữa các miếng bánh
                            centerSpaceRadius: 70, // LỖ RỔNG Ở GIỮA
                            sections: _showingSections(totalExpense, totalIncome, total), //gọi hàm tạo miếng bánh
                          ),
                        ),
                        // Text số dư ở giữa lỗ tròn
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("SỐ DƯ", style: TextStyle(color: Colors.grey[500], fontSize: 12, letterSpacing: 1.2)),
                              const SizedBox(height: 5),
                              Text(
                                NumberFormat.compact(locale: 'vi_VN').format(balance),
                                style: TextStyle(
                                  fontSize: 28, 
                                  fontWeight: FontWeight.bold,
                                  color: balance >= 0 ? AppColors.income : AppColors.expense, // toán tử 3 ngôi
                                  shadows: [
                                    BoxShadow(
                                      color: (balance >= 0 ? AppColors.income : AppColors.expense).withOpacity(0.5),
                                      blurRadius: 15,
                                    )
                                  ]
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 50),

                  // --- CHI TIẾT (Cards) ---
                  _buildDetailCard(
                    title: "Thu nhập",
                    amount: totalIncome,
                    total: total, 
                    color: AppColors.income,
                    icon: Icons.arrow_upward,
                  ),
                  const SizedBox(height: 20),
                  _buildDetailCard(
                    title: "Chi tiêu",
                    amount: totalExpense,
                    total: total,
                    color: AppColors.expense,
                    icon: Icons.arrow_downward,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Hàm tạo các miếng bánh 
  List<PieChartSectionData> _showingSections(double expense, double income, double total) {
    return List.generate(2, (i) {  // kiểm tra i có trùng với index miếng được chạm không , list tạo ra 2 miếng
      final isTouched = i == touchedIndex;
      final radius = isTouched ? 60.0 : 50.0; 
      final widgetSize = isTouched ? 55.0 : 40.0;
      
      // Miếng 0: Chi tiêu (Expense)
      if (i == 0) { 
        double percentage = total == 0 ? 0 : (expense / total * 100);  // tính %
        return PieChartSectionData(
          color: AppColors.expense, // Màu hồng Neon
          value: expense,
          title: '${percentage.toStringAsFixed(1)}%',// giữ 1 chữ số thập phân đỡ dài
          radius: radius, 
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white, // Chữ % màu trắng
          ),
          
          
          titlePositionPercentageOffset: 0.45, // % ở khoảng cách 45% từ tâm ra ngoài
          
          badgeWidget: _Badge(   // Icon nổi trên biểu đồ 
            Icons.shopping_bag_outlined, 
            size: widgetSize, 
            color: AppColors.expense
          ),
          // Đẩy Icon bay ra ngoài rìa
          badgePositionPercentageOffset: 1.3, 
        );
      } 
      // Miếng 1: Thu nhập (Income)
      else {
        double percentage = total == 0 ? 0 : (income / total * 100);
        return PieChartSectionData(
          color: AppColors.income, // Màu xanh Neon
          value: income,
          title: '${percentage.toStringAsFixed(1)}%',// giữ 1 chữ số thập phân đỡ dài
          radius: radius,
          titleStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black, // Chữ % màu đen cho dễ đọc trên nền xanh sáng
          ),
          
          
          titlePositionPercentageOffset: 0.45, // % ở khoảng cách 45% từ tâm ra ngoài
          
          badgeWidget: _Badge(
            Icons.attach_money, 
            size: widgetSize, 
            color: AppColors.income
          ),
          // Đẩy Icon bay ra ngoài rìa
          badgePositionPercentageOffset: 1.3, 
        );
      }
    });
  }

  Widget _buildDetailCard({
    required String title,
    required double amount,
    required double total,
    required Color color,
    required IconData icon,
  }) {
    double percentage = total == 0 ? 0 : (amount / total); 

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardColor, // Màu nền Card xám đậm
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10), // Viền mỏng
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1), // Phát sáng nhẹ theo màu
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, 
            children: [
              Row( 
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: color.withOpacity(0.5)),
                    ),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                      Text(
                        "${(percentage * 100).toStringAsFixed(1)}%", // chuyển thành %
                        style: TextStyle(color: Colors.grey[500], fontSize: 12) 
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(amount), 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color, shadows: [
                  Shadow(color: color.withOpacity(0.5), blurRadius: 10)
                ]),
              ),
            ],
          ),
          const SizedBox(height: 15), 
          // Thanh Progress Bar Neon
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator( // thanh năng lượng 
              value: percentage, // giá trị từ 0.0 đến 1.0, vd thu 7tr thì dài 0.7
              minHeight: 6,
              backgroundColor: Colors.black, // Nền thanh đen 
              valueColor: AlwaysStoppedAnimation<Color>(color), 
            ),
          )
        ],
      ),
    );
  }
}

// Widget Icon nổi trên biểu đồ (Badge)
class _Badge extends StatelessWidget {
  const _Badge(this.icon, {required this.size, required this.color});
  final IconData icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer( 
      duration: PieChart.defaultDuration, // đồng bộ tốc độ phóng to thu nhỏ với biểu đồ
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.cardColor, // Nền icon là màu Card  
        shape: BoxShape.circle, 
        border: Border.all(color: color, width: 2), // Viền Neon
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.4), offset: const Offset(0, 3), blurRadius: 6), 
        ],
      ),
      child: Center(child: Icon(icon, color: color, size: size * 0.6)), // kích thước icon bằng 60% kích thước vòng tròn chứa nó
    );
  }
}