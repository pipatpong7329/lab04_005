import 'package:flutter/material.dart';

enum ActiveField { weight, height, none }

class BmiPage extends StatefulWidget {
  const BmiPage({super.key});

  @override
  State<BmiPage> createState() => _BmiPageState();
}

class _BmiPageState extends State<BmiPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  String result = "";
  
  ActiveField _activeField = ActiveField.none;

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }

  void calculateBmi() {
    if (formKey.currentState!.validate()) {
      if (weightController.text.isEmpty || heightController.text.isEmpty) {
        setState(() {
          result = "กรุณาป้อนข้อมูลให้ครบถ้วน";
        });
        return;
      }
      
      double weight = double.parse(weightController.text);
      double height = double.parse(heightController.text);
      double heightInMeter = height / 100;
      
      print("น้ำหนัก (กก.): $weight");
      print("ส่วนสูง (ซม.): $height");

      double bmi = weight / (heightInMeter * heightInMeter); 
      
      String status = _getBmiStatus(bmi);
      
      setState(() {
        result = "ค่า BMI ของคุณคือ: ${bmi.toStringAsFixed(2)}\n($status)";
      });
    }
  }

  String _getBmiStatus(double bmi) {
    if (bmi < 18.5) return 'น้ำหนักน้อย / ผอม';
    if (bmi < 23.0) return 'ปกติ / สมส่วน';
    if (bmi < 25.0) return 'น้ำหนักเกิน';
    if (bmi < 30.0) return 'อ้วนระดับ 1';
    if (bmi < 35.0) return 'อ้วนระดับ 2';
    if (bmi < 40.0) return 'อ้วนระดับ 3';
    return 'อ้วนระดับสูงสุด';
  }

  void _updateTextField(String value) {
    TextEditingController controller;
    if (_activeField == ActiveField.weight) {
      controller = weightController;
    } else if (_activeField == ActiveField.height) {
      controller = heightController;
    } else {
      return;
    }

    if (value == 'DEL') {
      if (controller.text.isNotEmpty) {
        controller.text = controller.text.substring(0, controller.text.length - 1);
      }
    } else if (value == 'CLR') {
        controller.clear();
    } else if (value == '.' && controller.text.contains('.')) {
      return;
    } else {
      controller.text += value;
    }
    controller.selection = TextSelection.fromPosition(
      TextPosition(offset: controller.text.length)
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("BMI Calculator"),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("น้ำหนัก (กิโลกรัม)"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: weightController,
                      hintText: "กรอกน้ำหนัก (กก.)",
                      field: ActiveField.weight,
                      icon: Icons.monitor_weight,
                    ),
                    const SizedBox(height: 20),
                    const Text("ส่วนสูง (เซนติเมตร)"),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: heightController,
                      hintText: "กรอกส่วนสูง (ซม.)",
                      field: ActiveField.height,
                      icon: Icons.height,
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: calculateBmi,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        child: const Text(
                          "คำนวณ BMI",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Center(
                      child: Text(
                        result,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_activeField != ActiveField.none)
            _buildNumberPad(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required ActiveField field,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: () {
        setState(() {
          _activeField = field;
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'กรุณากรอกข้อมูล';
        }
        if (double.tryParse(value) == null || double.parse(value) <= 0) {
          return 'กรุณากรอกตัวเลขที่ถูกต้อง';
        }
        return null;
      },
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.blue), 
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ),
        hintText: hintText,
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(32)),
          borderSide: BorderSide(color: _activeField == field ? Colors.blue : Colors.grey, width: 2.0),
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color: Colors.grey[200],
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('7'), _buildNumberButton('8'), _buildNumberButton('9'), _buildActionButton('DEL', Icons.backspace),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('4'), _buildNumberButton('5'), _buildNumberButton('6'), _buildActionButton('CLR', Icons.clear_all),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('1'), _buildNumberButton('2'), _buildNumberButton('3'), 
              _buildActionButton('DONE', Icons.done, color: Colors.green, action: () {
                  setState(() {
                    _activeField = ActiveField.none;
                  });
              }),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('0', flex: 2),
              _buildNumberButton('.'),
              Expanded(child: Container()), 
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(String text, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () => _updateTextField(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.blueGrey,
            padding: const EdgeInsets.all(15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            minimumSize: const Size(60, 60),
          ),
          child: Text(text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon, {Color color = Colors.red, Function()? action}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: action ?? () => _updateTextField(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            minimumSize: const Size(60, 60),
          ),
          child: Icon(icon, size: 28),
        ),
      ),
    );
  }
}