import 'package:flutter/material.dart';
import 'result_page.dart';

class BodyAnalysisPage extends StatefulWidget {
  const BodyAnalysisPage({super.key});

  @override
  State<BodyAnalysisPage> createState() => _BodyAnalysisPageState();
}

class _BodyAnalysisPageState extends State<BodyAnalysisPage> {
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String gender = 'female';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Body Analysis',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _genderSelector(),
            const SizedBox(height: 20),
            _inputCard(),
            const SizedBox(height: 24),
            _analyzeButton(),
          ],
        ),
      ),
    );
  }

  Widget _genderSelector() {
    return Row(
      children: [
        _genderCard(
          icon: Icons.female,
          label: 'Female',
          value: 'female',
        ),
        const SizedBox(width: 16),
        _genderCard(
          icon: Icons.male,
          label: 'Male',
          value: 'male',
        ),
      ],
    );
  }

  Widget _genderCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isSelected = gender == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => gender = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00BFA6) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 36,
                  color: isSelected ? Colors.white : Colors.grey),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          _inputField('Age (years)', _ageController),
          const SizedBox(height: 16),
          _inputField('Weight (kg)', _weightController),
          const SizedBox(height: 16),
          _inputField('Height (cm)', _heightController),
        ],
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF6F8FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _analyzeButton() {
  return SizedBox(
    width: double.infinity,
    height: 56,
    child: ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultPage(
              gender: gender,
              age: int.parse(_ageController.text),
              weight: double.parse(_weightController.text),
              height: double.parse(_heightController.text),
            ),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00BFA6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: const Text(
        'Analyze Body',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
  );
  }
}