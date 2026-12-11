import 'package:material_ui/material_ui.dart';

class TaxiFareUi extends StatefulWidget {
  const TaxiFareUi({super.key});

  @override
  State<TaxiFareUi> createState() => _TaxiFareUiState();
}

class _TaxiFareUiState extends State<TaxiFareUi> {
  // 1. ตัวแปรควบคุมช่องกรอกข้อความ (Controller) และเก็บผลลัพธ์ค่าโดยสาร
  final TextEditingController _distanceCtrl = TextEditingController(); // ช่องกรอกระยะทาง (กม.)
  final TextEditingController _trafficTimeCtrl = TextEditingController(); // ช่องกรอกเวลารถติด (นาที)

  double _totalFare = 0.0; // เก็บผลลัพธ์ค่าโดยสารรวมที่จะนำไปแสดงบนหน้าจอ

  // คืนหน่วยความจำให้ระบบเมื่อปิดหน้าจอนี้
  @override
  void dispose() {
    _distanceCtrl.dispose();
    _trafficTimeCtrl.dispose();
    super.dispose();
  }


  // 2. ฟังก์ชันแสดงแถบแจ้งเตือน (SnackBar) ด้านล่างหน้าจอเมื่อกรอกข้อมูลไม่ถูกต้อง
  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar() // ซ่อนแถบเดิมก่อนถ้ากดซ้ำ
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFF44336), // สีแดงแจ้งเตือน
          behavior: SnackBarBehavior.floating, // ลอยเหนือขอบล่างเล็กน้อย
          duration: const Duration(seconds: 2), // แสดง 2 วินาทีแล้วหายไปเอง
        ),
      );
  }

  // 3. สูตรคำนวณค่าโดยสารตามระยะทาง
  double _calculateDistanceFare(double distance) {
    double fare = 35.0; // ค่าเริ่มต้น (0 - 1 กิโลเมตรแรก)
    if (distance <= 1) {
      return fare;
    }

    double remaining = distance - 1; // ระยะทางที่เหลือหลังจากหัก 1 กม. แรก

  // 1 - 10 (สูงสุด 9 กม.) คิด กม. ละ 6.50 บาท
    final double tier1 = remaining.clamp(0.0, 9.0).toDouble();
    fare += tier1 * 6.50;
    remaining -= tier1;

    //10 - 20 (สูงสุด 10 กม.) คิด กม. ละ 7.00 บาท
    final double tier2 = remaining.clamp(0.0, 10.0).toDouble();
    fare += tier2 * 7.00;
    remaining -= tier2;

    //20 - 40 (สูงสุด 20 กม.) คิด กม. ละ 8.00 บาท
    final double tier3 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier3 * 8.00;
    remaining -= tier3;

    //40 - 60 (สูงสุด 20 กม.) คิด กม. ละ 8.50 บาท
    final double tier4 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier4 * 8.50;
    remaining -= tier4;

    //60 - 80 (สูงสุด 20 กม.) คิด กม. ละ 9.00 บาท
    final double tier5 = remaining.clamp(0.0, 20.0).toDouble();
    fare += tier5 * 9.00;
    remaining -= tier5;

    //เกิน 80 กม. ขึ้นไป คิด กม. ละ 10.50 บาท
    if (remaining > 0) {
      fare += remaining * 10.50;
    }

    return fare;
  }

  // 4. ฟังก์ชันเมื่อกดปุ่ม "คำนวณค่าโดยสาร"
  void _calculateFare() {
    FocusScope.of(context).unfocus(); // ซ่อนคีย์บอร์ดอัตโนมัติ
    // ดึงข้อความจากช่องกรอกและตัดช่องว่างหัว-ท้ายออก
    final String distanceText = _distanceCtrl.text.trim();
    final String trafficText = _trafficTimeCtrl.text.trim();

    // ตรวจสอบว่ากรอกระยะทางหรือยัง
    if (distanceText.isEmpty) {
      _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    // แปลงระยะทางเป็นตัวเลขทศนิยม (double) และเช็กว่าไม่ติดลบ
    final double? distance = double.tryParse(distanceText);
    if (distance == null || distance < 0) {
      _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    // แปลงเวลารถติด (ถ้าไม่ได้กรอก ให้ถือว่าเป็น 0 นาที)
    double trafficMinutes = 0;
    if (trafficText.isNotEmpty) {
      final double? parsedTraffic = double.tryParse(trafficText);
      if (parsedTraffic == null || parsedTraffic < 0) {
        _showWarningSnackBar('กรุณากรอกข้อมูลให้ครบถ้วน');
        return;
      }
      trafficMinutes = parsedTraffic;
    }

    // คำนวณค่าระยะทาง + ค่ารถติด (แก้ค่ารถติดต่อนาทีได้ที่เลข 3.0)
    final double distanceFare = _calculateDistanceFare(distance);
    final double trafficFare = trafficMinutes * 3.0;

    // อัปเดตค่าบนหน้าจอด้วย setState
    setState(() {
      _totalFare = distanceFare + trafficFare;
    });
  }

  // 5. ฟังก์ชันเมื่อกดปุ่ม "ยกเลิก" (ล้างข้อมูลทั้งหมดและรีเซ็ตเป็น 0.00)
  void _resetForm() {
    FocusScope.of(context).unfocus(); // ซ่อนคีย์บอร์ด
    setState(() {
      _distanceCtrl.clear();
      _trafficTimeCtrl.clear();
      _totalFare = 0.0;
    });
  }
  // 6. ส่วนออกแบบหน้าตา UI ของหน้าจอ
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // สีพื้นหลังของหน้าจอ

      // ------------------------- แถบหัวข้อด้านบน (AppBar) -------------------------
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC107), // สีเหลืองหลักของแถบด้านบน
        elevation: 0,
        title: const Text(
          'Taxi Fare',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),

      // ------------------------- เนื้อหาหลักของหน้าจอ -------------------------
      body: SafeArea(
        child: SingleChildScrollView(
          // ระยะห่างขอบซ้าย-ขวา (28) และ บน-ล่าง (24)
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // ขยายปุ่ม/ช่องกรอกให้เต็มความกว้าง
            children: [
              const SizedBox(height: 8),

              // ---------------- ส่วนโลโก้แท็กซี่ ----------------
              Center(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 170, // ปรับขนาดความกว้างโลโก้ได้ที่นี่
                  height: 170, // ปรับขนาดความสูงโลโก้ได้ที่นี่
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),

              // ---------------- หัวข้อหลัก ----------------
              const Text(
                'คำนวณค่าโดยสารแท็กซี่',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // ---------------- ช่องกรอกที่ 1: ระยะทาง (กิโลเมตร) ----------------
              const Text(
                'ระยะทาง (กิโลเมตร) 🛣️',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _distanceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true, // เปิดคีย์บอร์ดตัวเลขและจุดทศนิยม
                ),
                decoration: InputDecoration(
                  hintText: 'กรุณากรอกระยะทาง',
                  hintStyle: const TextStyle(color: Colors.black54),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  // ขอบช่องกรอกตอนปกติ
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  // ขอบช่องกรอกตอนกำลังพิมพ์
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFFFFC107),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // ---------------- ช่องกรอกที่ 2: เวลารถติด (นาที) ----------------
              const Text(
                'เวลารถติด (นาที) ⏰',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _trafficTimeCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'กรุณากรอกเวลารถติด',
                  hintStyle: const TextStyle(color: Colors.black54),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: Color(0xFFFFC107),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ---------------- ปุ่มคำนวณค่าโดยสาร (สีเหลือง) ----------------
              SizedBox(
                height: 50, // ความสูงปุ่ม
                child: ElevatedButton(
                  onPressed: _calculateFare,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107), // สีพื้นหลังปุ่ม
                    foregroundColor: Colors.white, // สีตัวอักษรในปุ่ม
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'คำนวณค่าโดยสาร',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ---------------- ปุ่มยกเลิก / ล้างข้อมูล (สีเทา) ----------------
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _resetForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9E9E9E), // สีเทา
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'ยกเลิก',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // ---------------- กล่องแสดงผลค่าโดยสาร (สีเหลืองอ่อน) ----------------
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 22,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEB3), // สีพื้นหลังกล่องแสดงผล
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'ค่าโดยสารแท็กซี่',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // ตัวเลขผลลัพธ์ แสดงทศนิยม 2 ตำแหน่ง
                    Text(
                      _totalFare.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Color(0xFFF44336), // สีแดง-ส้ม
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'บาท',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
