import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/transaction.dart'; // Import model vừa tạo
import 'screens/home_screen2.dart';
import 'constants/app_colors.dart';
void main() async { // async vì có chỗ phải chờ await, main phải bất đồng bộ
  //  Khởi tạo Hive
  await Hive.initFlutter(); // tìm đường dẫn lưu trữ trên thiết bị

  //  dùng adapter   (để Hive hiểu được class Transaction)
  Hive.registerAdapter(TransactionAdapter()); 

  //  Mở cái hộp box chứa dữ liệu tên moneyBox
  await Hive.openBox<Transaction>('moneyBox');

  runApp(const MyApp()); // khởi động giao diện ứng dụng
} // awai vì khởi tạo, mở file databate là tác vụ đọc ghi tốn tgian, không await là bị crash app vì kh có chổ lưu dữ liệu 

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, //  tắt chữ debug trên góc
      title: 'Quản Lý Chi Tiêu',
      theme: ThemeData.dark().copyWith( // Sử dụng theme tối làm nền tảng
        scaffoldBackgroundColor: AppColors.backgroundColor, 
        primaryColor: AppColors.primaryColor, 
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.backgroundColor,
          elevation: 0,
        ),
        cardColor: AppColors.cardColor,
        // Chỉnh màu cho các nút bấm, lịch...
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryColor, 
          secondary: AppColors.accentColor,   
          surface: AppColors.cardColor,
        ),
      ),
      home: const HomeScreen2(), 
    );
  }
}