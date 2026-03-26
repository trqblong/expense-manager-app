import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../constants/app_colors.dart'; // import file màu chung

// Class định dạng tiền tệ 
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.selection.baseOffset == 0) return newValue; // nếu xóa hết thì trả về rỗng
    double value = double.parse(newValue.text.replaceAll('.', '').replaceAll(',', '')); // bỏ dấu chấm, dấu phẩy rồi chuyển thành số
    final formatter = NumberFormat('#,###', 'vi_VN'); // thêm dấu chấm phân cách
    String newText = formatter.format(value);
    return newValue.copyWith(text: newText, selection: TextSelection.collapsed(offset: newText.length)); // đặt con trỏ cuối cùng
  }
}

class AddTransactionScreen extends StatefulWidget { // wiget nhập liệu 2 chức năng thêm sửa
  final Transaction? transactionToEdit;// khai báo nullable, nếu null là thêm mới, không null là sửa

  const AddTransactionScreen({super.key, this.transactionToEdit});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isExpense = true;
  String _selectedCategory = 'Ăn uống'; // gán mặc định để không bị null

  @override
  void initState() { 
    super.initState();  
    if (widget.transactionToEdit != null) {
      final tx = widget.transactionToEdit!; // lấy giao dịch cần sửa
      final formatter = NumberFormat('#,###', 'vi_VN'); 
      _amountController.text = formatter.format(tx.amount);
      _selectedDate = tx.date;   // điền ngày và loại thu chi cũ
      _isExpense = tx.isExpense; 

      if (tx.title.contains(' (')) { // tách tên danh mục và ghi chú nếu có, cắt chuỗi
        List<String> parts = tx.title.split(' ('); // vd ăn uống(tối)
        _selectedCategory = parts[0]; // ăn uống
        _noteController.text = parts[1].replaceAll(')', ''); // tối 
      } else {
        _selectedCategory = tx.title;
        _noteController.text = '';
      }
    } else {
      _selectedCategory = _isExpense ? expenseCategories[0]['name'] : incomeCategories[0]['name'];// mặc định chọn danh mục đầu
    }
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      // Tùy chỉnh màu sắc lịch cho hợp Dark Mode
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: _isExpense ? AppColors.expense : AppColors.income, // Màu nút chọn
              onPrimary: Colors.black, // Màu chữ trên nút
              surface: AppColors.cardColor, // Nền lịch
              onSurface: Colors.white, // Chữ ngày tháng
            ),
          ),
          child: child!, // không null
        );
      },
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() => _selectedDate = pickedDate);
    });
  }

  void _submitData() {
    final enteredAmount = double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0; // bỏ dấu chấm rồi chuyển thành số, nếu lỗi trả về 0

    if (enteredAmount <= 0) { // ktra số tiền 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Vui lòng nhập số tiền hợp lệ!', style: TextStyle(color: Colors.black)),
          backgroundColor: _isExpense ? AppColors.expense : AppColors.income,
        ),
      );
      return;
    }

    String finalTitle = _selectedCategory; // gộp tên danh mục và ghi chú
    if (_noteController.text.isNotEmpty) { 
      finalTitle += " (${_noteController.text})";
    }

    if (widget.transactionToEdit != null) { // nếu có giao dịch truyền vào là sửa
      var tx = widget.transactionToEdit!;
      tx.title = finalTitle;
      tx.amount = enteredAmount;
      tx.date = _selectedDate;
      tx.isExpense = _isExpense;
      tx.save();// hàm tự cập nhật lại trong Hive, tự biết vị trí key của transaction 
    } else { // thêm mới
      final newTx = Transaction(  
        title: finalTitle,
        amount: enteredAmount,
        date: _selectedDate,
        isExpense: _isExpense,
      );
      Hive.box<Transaction>('moneyBox').add(newTx); //thêm vào box
    }

    Navigator.of(context).pop(); // đóng màn hình
  }

  @override
  Widget build(BuildContext context) {
    final currentCategories = _isExpense ? expenseCategories : incomeCategories;
    final isEditing = widget.transactionToEdit != null;
    
    // Lấy màu chủ đạo hiện tại (Hồng hoặc Xanh)
    final currentColor = _isExpense ? AppColors.expense : AppColors.income;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor, // Nền đen Neon
      appBar: AppBar(
        title: Text(
          isEditing ? 'Sửa giao dịch' : 'Thêm giao dịch',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.backgroundColor, // Giữ AppBar đen 
        iconTheme: const IconThemeData(color: Colors.white), 
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView( // cuộn
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              //  Nhập số tiền 
              TextField(
                controller: _amountController,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32, 
                  fontWeight: FontWeight.bold, 
                  color: currentColor, // Chữ màu Neon
                  shadows: [Shadow(color: currentColor.withOpacity(0.5), blurRadius: 15)] // Phát sáng
                ),
                decoration: InputDecoration( 
                  hintText: '0',
                  hintStyle: TextStyle(color: Colors.grey[800]),
                  suffixText: 'đ',
                  suffixStyle: TextStyle(color: currentColor, fontSize: 20),
                  border: InputBorder.none, 
                ),
                keyboardType: TextInputType.number,// chỉ cho nhập số
                cursorColor: currentColor, 
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, CurrencyInputFormatter()],// định dạng tiền
                autofocus: !isEditing,// tự động mở bàn phím khi thêm mới
              ),
              
              Divider(thickness: 1, color: Colors.grey[800]), // gạch ngang
              const SizedBox(height: 10),
              
              //  Choice Chip (Nút chọn Thu/Chi) 
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [ 
                  _buildNeonChip('Chi tiêu', _isExpense, AppColors.expense),
                  const SizedBox(width: 20),
                  _buildNeonChip('Thu nhập', !_isExpense, AppColors.income),
                ],
              ),

              const SizedBox(height: 30),

              //  Grid chọn Danh mục
              
              Align(  // chữ DANH MỤC bên trái
                alignment: Alignment.centerLeft,  
                child: Text("DANH MỤC", style: TextStyle(color: Colors.grey[500], fontSize: 12, letterSpacing: 1.2))
              ),
              const SizedBox(height: 15),
              
              
              GridView.builder(
                
                shrinkWrap: true, //  shrinkWrap: true -> Giúp GridView chỉ chiếm chiều cao vừa đủ cho các item
                
                physics: const NeverScrollableScrollPhysics(),// NeverScrollableScrollPhysics -> Tắt cuộn của riêng nó, 
                //dùng cuộn của màn hình chính
                
                itemCount: currentCategories.length, // số lượng danh mục hiện có 
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount( // chia lưới
                  crossAxisCount: 4,
                  childAspectRatio: 0.75,
                  // Thêm khoảng cách giữa các ô cho thoáng
                  mainAxisSpacing: 10, 
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, index) { 
                  final cat = currentCategories[index]; // lấy danh mục hiện tại
                  final isSelected = _selectedCategory == cat['name'];  // ktra có được chọn hay không
                  
                  return GestureDetector(  // bắt sự kiện chạm
                    onTap: () {  
                      setState(() {// cập nhật giao diện
                        _selectedCategory = cat['name']; // cập nhật danh mục được chọn
                      });
                    },
                    child: Column(
                      children: [
                        AnimatedContainer(  
                          duration: const Duration(milliseconds: 200), // hiệu ứng chuyển đổi mượt đét
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? currentColor.withOpacity(0.2)  
                                : AppColors.cardColor,
                            shape: BoxShape.circle,
                            border: isSelected 
                                ? Border.all(color: currentColor, width: 2) 
                                : Border.all(color: Colors.transparent),
                            boxShadow: isSelected 
                                ? [BoxShadow(color: currentColor.withOpacity(0.4), blurRadius: 10)] 
                                : [],
                          ),
                          child: Icon(
                            cat['icon'], 
                            color: isSelected ? currentColor : Colors.grey[600],
                            size: 24, 
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat['name'], 
                          style: TextStyle(
                            fontSize: 12, 
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : Colors.grey[600]
                          ),
                          textAlign: TextAlign.center,
                        )
                      ],
                    ),
                  );
                },
              ),

              //  Ô Ghi chú
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: AppColors.cardColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TextField(
                  controller: _noteController,
                  style: const TextStyle(color: Colors.white), // Chữ nhập màu trắng
                  cursorColor: currentColor,
                  decoration: InputDecoration(
                    icon: Icon(Icons.note, color: Colors.grey[500]),
                    labelText: 'Ghi chú (Tùy chọn)',
                    labelStyle: TextStyle(color: Colors.grey[500]),
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              //  Chọn ngày
              GestureDetector(
                onTap: _presentDatePicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.grey[500]),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          DateFormat('dd/MM/yyyy').format(_selectedDate),
                          style: const TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                      Text(
                        'Đổi ngày', 
                        style: TextStyle(fontWeight: FontWeight.bold, color: currentColor)
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              //  Nút Lưu (Glow Button)
              Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: currentColor.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentColor,
                    foregroundColor: Colors.black, // Chữ màu đen trên nền Neon sẽ dễ đọc
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  onPressed: _submitData,
                  child: Text(
                    isEditing ? 'CẬP NHẬT' : 'LƯU GIAO DỊCH', 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget con để vẽ nút chọn Thu/Chi 
  Widget _buildNeonChip(String label, bool isSelected, Color color) {
    return GestureDetector( 
      onTap: () {
        setState(() {
          if (label == 'Chi tiêu') {
            _isExpense = true;
            if (widget.transactionToEdit == null) _selectedCategory = expenseCategories[0]['name'];
          } else {
            _isExpense = false;
            if (widget.transactionToEdit == null) _selectedCategory = incomeCategories[0]['name'];
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200), // chuyển đổi mượt
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12), 
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.cardColor, 
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? color : Colors.transparent, 
          ),
          boxShadow: isSelected 
              ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)]  
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.grey, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}