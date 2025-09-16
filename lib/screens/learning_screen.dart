import 'package:flutter/material.dart';
import '../models/criteria.dart';
import '../models/alternative.dart';
import '../utils/smart_method.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  final List<TextEditingController> _criteriaControllers = [];
  final List<TextEditingController> _weightControllers = [];
  final List<TextEditingController> _alternativeControllers = [];
  final List<List<TextEditingController>> _valueControllers = [];

  List<Criteria> criteriaList = [];
  List<Alternative> alternatives = [];
  List<Map<String, dynamic>> results = [];
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    // Initialize with sample data
    _criteriaControllers.addAll([
      TextEditingController(text: 'Kualitas Produk'),
      TextEditingController(text: 'Harga'),
      TextEditingController(text: 'Layanan Pelanggan'),
      TextEditingController(text: 'Garansi'),
    ]);

    _weightControllers.addAll([
      TextEditingController(text: '0.4'),
      TextEditingController(text: '0.3'),
      TextEditingController(text: '0.2'),
      TextEditingController(text: '0.1'),
    ]);

    _alternativeControllers.addAll([
      TextEditingController(text: 'Produk A'),
      TextEditingController(text: 'Produk B'),
      TextEditingController(text: 'Produk C'),
    ]);

    // Initialize value controllers
    for (int i = 0; i < 3; i++) {
      List<TextEditingController> row = [];
      for (int j = 0; j < 4; j++) {
        row.add(TextEditingController(text: '${80 + (i * 5) + (j * 2)}'));
      }
      _valueControllers.add(row);
    }
  }

  void _calculateSMART() {
    // Build criteria list
    criteriaList.clear();
    for (int i = 0; i < _criteriaControllers.length; i++) {
      if (_criteriaControllers[i].text.isNotEmpty &&
          _weightControllers[i].text.isNotEmpty) {
        criteriaList.add(Criteria(
          name: _criteriaControllers[i].text,
          weight: double.tryParse(_weightControllers[i].text) ?? 0.0,
          type: i == 1 ? 'cost' : 'benefit', // Harga is cost criteria
        ));
      }
    }

    // Build alternatives list
    alternatives.clear();
    for (int i = 0; i < _alternativeControllers.length; i++) {
      if (_alternativeControllers[i].text.isNotEmpty) {
        List<double> values = [];
        for (int j = 0; j < _valueControllers[i].length; j++) {
          values.add(double.tryParse(_valueControllers[i][j].text) ?? 0.0);
        }
        alternatives.add(Alternative(
          name: _alternativeControllers[i].text,
          values: values,
        ));
      }
    }

    // Calculate SMART
    if (criteriaList.isNotEmpty && alternatives.isNotEmpty) {
      results = SmartMethod.calculate(criteriaList, alternatives);
      setState(() {
        _showResults = true;
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _criteriaControllers) {
      controller.dispose();
    }
    for (var controller in _weightControllers) {
      controller.dispose();
    }
    for (var controller in _alternativeControllers) {
      controller.dispose();
    }
    for (var row in _valueControllers) {
      for (var controller in row) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analisis SMART'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.lightBlueAccent],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sistem Pendukung Keputusan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Metode Simple Multi-Attribute Rating Technique (SMART)',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Criteria Section
            _buildSectionTitle('Kriteria dan Bobot'),
            const SizedBox(height: 15),
            _buildCriteriaTable(),
            const SizedBox(height: 30),

            // Alternatives Section
            _buildSectionTitle('Alternatif dan Nilai'),
            const SizedBox(height: 15),
            _buildAlternativesTable(),
            const SizedBox(height: 30),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateSMART,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Hitung dengan Metode SMART',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Results Section
            if (_showResults) ...[
              _buildSectionTitle('Hasil Analisis SMART'),
              const SizedBox(height: 15),
              _buildResultsTable(),
              const SizedBox(height: 20),
              _buildRecommendation(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildCriteriaTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Kriteria',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Bobot',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Tipe',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ...List.generate(_criteriaControllers.length, (index) {
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _criteriaControllers[index],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Nama kriteria',
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _weightControllers[index],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: '0.0',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: index == 1
                            ? Colors.red.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        index == 1 ? 'Cost' : 'Benefit',
                        style: TextStyle(
                          color: index == 1 ? Colors.red : Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAlternativesTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Alternatif',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...List.generate(_criteriaControllers.length, (index) {
                  return Expanded(
                    child: Text(
                      _criteriaControllers[index].text.isNotEmpty
                          ? _criteriaControllers[index].text
                          : 'K${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }),
              ],
            ),
          ),
          // Rows
          ...List.generate(_alternativeControllers.length, (index) {
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _alternativeControllers[index],
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Nama alternatif',
                      ),
                    ),
                  ),
                  ...List.generate(_valueControllers[index].length, (j) {
                    return Expanded(
                      child: TextField(
                        controller: _valueControllers[index][j],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: '0',
                        ),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResultsTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Alternatif',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Skor',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Ranking',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ...List.generate(results.length, (index) {
            final result = results[index];
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: index == 0 ? Colors.green.withOpacity(0.1) : null,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      result['name'],
                      style: TextStyle(
                        fontWeight:
                            index == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      result['score'].toStringAsFixed(3),
                      style: TextStyle(
                        fontWeight:
                            index == 0 ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: index == 0
                            ? Colors.green
                            : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: index == 0 ? Colors.white : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRecommendation() {
    if (results.isEmpty) return const SizedBox.shrink();

    final bestAlternative = results.first;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.green, Colors.lightGreen],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.recommend,
                color: Colors.white,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                'Rekomendasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Berdasarkan analisis SMART, ${bestAlternative['name']} adalah pilihan terbaik dengan skor ${bestAlternative['score'].toStringAsFixed(3)}.',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Alternatif ini memiliki nilai tertinggi setelah mempertimbangkan semua kriteria dan bobot yang telah ditentukan.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
