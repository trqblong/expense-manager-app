import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';// Để format tiền và ngày tháng
import '../models/transaction.dart';
import 'add_transaction_screen.dart';
import 'report_screen.dart';
import '../constants/app_colors.dart';
class HomeScreen2 extends StatefulWidget {
  const HomeScreen2({super.key});

  @override
  State<HomeScreen2> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen2> {
  late Box<Transaction> transactionBox; // khai báo hộp dữ liệu, late là khởi tạo sau trong initState

  @override
  void initState() {  // hàm này chạy đầu tiên và duy nhất khi màn hình bật 
    super.initState();
    transactionBox = Hive.box<Transaction>('moneyBox'); // kết nối transationbox tới moneybox 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      backgroundColor: Colors.grey[100], // Nền xám nhạt để làm nổi bật nội dung
      body: ValueListenableBuilder( 
        valueListenable: transactionBox.listenable(), // nếu trong hộp có thay đổi thì vẽ lại màn hình 
        builder: (context, Box<Transaction> box, _) {
          // 1. Tính toán số liệu
          double totalIncome = 0;
          double totalExpense = 0;
          
          final transactions = box.values.toList().cast<Transaction>(); // chuyển dữ liệu trong box thành danh sách
          
          for (var item in transactions) { // duyệt  hóa đơn để tính 
            if (item.isExpense) {
              totalExpense += item.amount; 
            } else {
              totalIncome += item.amount;
            }
          }
          
          double totalBalance = totalIncome - totalExpense;  // tính số dư hiện tại
          
          // Sắp xếp ngày mới nhất lên đầu
          transactions.sort((a, b) => b.date.compareTo(a.date)); 

          return Column( // chia giao diện   
            children: [ 
              // --- PHẦN HEADER  ---
              _buildModernHeader(totalBalance, totalIncome, totalExpense),

              // --- PHẦN DANH SÁCH ---
              const Padding(
                padding: EdgeInsets.only(left: 20, top: 20, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft, // căn giữa bên trái 
                  child: Text(
                    "Giao dịch gần đây",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ),
              ),

              Expanded( // chiếm phần còn lại của cột
                child: transactions.isEmpty // kiểm xem có giao dịch nào không 
                    ? Center( 
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox, size: 60, color: Colors.grey[300]),
                            const SizedBox(height: 10), // khoang cách giữa icon và text
                            Text("Chưa có giao dịch nào", style: TextStyle(color: Colors.grey[500])),
                          ],
                        ),
                      )
                    : ListView.builder( // dùng ListView.builder để hiển thị danh sách giao dịch dàis
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        physics: const BouncingScrollPhysics(), // Hiệu ứng cuộn mượt kiểu iOS
                        itemCount: transactions.length, // đếm số lượng item trong danh sách
                        itemBuilder: (context, index) { // vẽ từng item trong danh sách
                          return _buildModernTransactionItem(transactions[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      
      // Nút Floating Action Button 
      floatingActionButton: FloatingActionButton(
        onPressed: () { // sự kiên nhấn nút
          Navigator.of(context).push( // context là vị trí widget hiện tại trong cây
            MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
          );
        },
        backgroundColor: const Color(0xFF425C5A), // 
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat, // Nút nằm giữa dưới 
    );
  }

  // --- WIDGET HEADER  ---
  Widget _buildModernHeader(double balance, double income, double expense) {
    return Container( 
     padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
      decoration: BoxDecoration(
        gradient: AppColors.neonGradient, // Dùng Gradient Tím Neon
        borderRadius: const BorderRadius.only( // only bo 2 góc dưới
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
       
        boxShadow: AppColors.neonShadow(AppColors.primaryColor),  //  đổ tím
      ),
      
      child: Column(
        children: [
          //  Tiêu đề + Icon Biểu đồ
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween, 
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Xin chào,", style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Text("Bảo Long", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.bar_chart, color: Colors.white),
                  onPressed: () {
                     Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const ReportScreen()),
                      );
                  },
                ),
              )
            ],
          ),
          const SizedBox(height: 30),
          
          // Số dư tổng 
          const Text("Tổng số dư hiện tại", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 5),
          Text(
            NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(balance), // định dạng dấu phẩy
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 30),

          // Hai ô Thu - Chi nhỏ bên dưới
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(Icons.arrow_downward, "Thu nhập", income, Colors.greenAccent),
              _buildSummaryItem(Icons.arrow_upward, "Chi tiêu", expense, Colors.redAccent),
            ],
          )
        ],
      ),
    );  
  }

  Widget _buildSummaryItem(IconData icon, String label, double amount, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(
              NumberFormat.simpleCurrency(locale: 'vi_VN', decimalDigits: 0).format(amount), 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)
            ),
          ],
        )
      ],
    );
  }

  // --- WIDGET ITEM GIAO DỊCH  
 
  Widget _buildModernTransactionItem(Transaction transaction) {
    // Xác định màu dựa trên Thu/Chi
    final color = transaction.isExpense ? AppColors.expense : AppColors.income; //Nếu là chi tiêu thì màu đỏ, ngược lại màu xanh

    return Dismissible(
      key: ValueKey(transaction.key),// khóa để định danh để  biết dòng nào bị xóa
      direction: DismissDirection.endToStart, // vuốt từ phải sang trái để xóa
      
      //  xác nhận xóa
      confirmDismiss: (direction) async {  // xác nhận xóa 
        return await showDialog( // chờ dialog hiện lên 
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: AppColors.cardColor,
              title: const Text("Xác nhận xóa", style: TextStyle(color: Colors.white)),
              content: Text(
                "Bạn có chắc muốn xóa giao dịch '${transaction.title}' không?",
                style: const TextStyle(color: Colors.white70)
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),//  hủy thoát dialog và trả về false
                  child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true), // xác nhận xóa, thoát dialog và trả về true
                  child: const Text("Xóa", style: TextStyle(color: Colors.red)),
                ),
              ],
            );
          },
        );
      },

      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.expense,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
             BoxShadow(color: AppColors.expense.withOpacity(0.5), blurRadius: 10) 
          ]
        ),
        child: const Icon(Icons.delete, color: Colors.black, size: 30),
      ),
      onDismissed: (direction) {
        transaction.delete(); // hàm xóa giao dịch khỏi Hive box
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Đã xóa thành công!')),
        );
      },
      
      // phần sửa
      child: GestureDetector( // gesture detector làm lớp cảm ứng để bắt sự kiện chạm
        onTap: () {
          // Chuyển sang màn hình Sửa  kèm dữ liệu cũ
          Navigator.of(context).push(
            MaterialPageRoute( 
              builder: (context) => AddTransactionScreen(
                transactionToEdit: transaction, // truyền dữ liệu giao dịch cần sửa
              ),
            ),
          );
        },
        
        
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2), 
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.5)),
                ),
                child: Icon(
                  getIconByName(transaction.title.split(' (')[0]), // cắt đoạn ghi chú trong ngoặc để tìm đúng icon hiển thị
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16, 
                        color: Colors.white
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy • HH:mm').format(transaction.date),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),

              Text(
                (transaction.isExpense ? "-" : "+") + 
                NumberFormat.simpleCurrency(locale: 'vi_VN', decimalDigits: 0, name: '').format(transaction.amount),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold, 
                  fontSize: 16,
                  shadows: [
                    Shadow(color: color, blurRadius: 10)
                  ]
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// const báo cho máy biết là cái Style này là bất biến, 
//không bao giờ thay đổi, nên máy chỉ cần vẽ nó 1
// lần và lưu vào bộ nhớ, không cần vẽ lại mỗi khi màn hình reload