import 'package:flutter/material.dart';

class AppColors {
  // 1. Nền (Background)
  static const Color backgroundColor = Color(0xFF121212); // Đen nhám (Không phải đen tuyền 000000 để đỡ hại mắt)
  static const Color cardColor = Color(0xFF1E1E1E);       // Xám đậm (Dùng cho các khối Card)
  
  // 2. Màu Neon chủ đạo (Accents)
  static const Color primaryColor = Color(0xFF7000FF);    // Tím Neon (Dùng cho nút bấm, Header)
  static const Color accentColor = Color(0xFF00E5FF);     // Xanh Cyan (Dùng cho điểm nhấn)

  // 3. Màu Thu - Chi (Neon rực rỡ)
  static const Color income = Color(0xFF00FFC2);  // Xanh Neon (Green-Cyan)
  static const Color expense = Color(0xFFFF295C); // Hồng Neon (Hot Pink)
  
  // 4. Màu chữ
  static const Color textPrimary = Colors.white;        // Chữ chính màu trắng
  static const Color textSecondary = Color(0xFFB3B3B3); // Chữ phụ màu xám

  // 5. Gradient Neon cho Header
  static const LinearGradient neonGradient = LinearGradient(
    colors: [Color(0xFF7000FF), Color(0xFFB500FF)], // Tím sang Hồng tím
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // 6. Hiệu ứng đổ bóng phát sáng (Neon Glow)
  static List<BoxShadow> neonShadow(Color color) {
    return [
      BoxShadow(
        color: color.withOpacity(0.4), // Màu bóng mờ
        blurRadius: 12,                // Độ nhòe lớn để tạo cảm giác phát sáng
        offset: const Offset(0, 4),
      ),
    ];
  }
}