import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
//  báo cho máy biết file code sinh ra sẽ tên là gì
part 'transaction.g.dart'; 

@HiveType(typeId: 1) // là đối tượng lưu trữ trong Hive với typeId = 1, khi tạo giao dịch thì có key tự lưu cho gd đó
class Transaction extends HiveObject {  // kế thừa từ HiveObject để có các phương thức lưu/xóa
  @HiveField(0)
  String title; // Tên giao dịch 

  @HiveField(1)
  double amount; // Số tiền

  @HiveField(2)
  DateTime date; // Ngày tháng

  @HiveField(3)
  bool isExpense; // True = Chi tiền, False = Thu tiền

  Transaction({
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
  });

}
// Danh sách danh mục Chi tiêu
final List<Map<String, dynamic>> expenseCategories = [
  {'icon': Icons.fastfood, 'name': 'Ăn uống'},
  {'icon': Icons.directions_bus, 'name': 'Di chuyển'},
  {'icon': Icons.house, 'name': 'Thuê nhà'},
  {'icon': Icons.local_hospital, 'name': 'Y tế'},
  {'icon': Icons.school, 'name': 'Giáo dục'},
  {'icon': Icons.shopping_bag, 'name': 'Mua sắm'},
  {'icon': Icons.receipt, 'name': 'Hóa đơn'},
  {'icon': Icons.sports_esports, 'name': 'Giải trí'},
];

// Danh sách danh mục Thu nhập
final List<Map<String, dynamic>> incomeCategories = [
  {'icon': Icons.attach_money, 'name': 'Lương'},
  {'icon': Icons.card_giftcard, 'name': 'Thưởng'},
  {'icon': Icons.trending_up, 'name': 'Đầu tư'},
  {'icon': Icons.store, 'name': 'Bán hàng'},
];

// Hàm tìm Icon dựa theo tên (Dùng cho HomeScreen )
IconData getIconByName(String name) { 
  // Tìm trong list chi tiêu
  for (var item in expenseCategories) {
    if (item['name'] == name) return item['icon'];
  }
  // Tìm trong list thu nhập
  for (var item in incomeCategories) {
    if (item['name'] == name) return item['icon'];
  }
  // Không thấy thì trả về icon mặc định
  return Icons.help_outline;
}