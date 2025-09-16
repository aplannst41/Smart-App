import 'package:flutter/material.dart';
import '../models/criteria.dart';
import '../models/alternative.dart';
import '../utils/smart_method.dart';
import '../data/firestore_service.dart';
import '../screens/history_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final List<TextEditingController> _criteriaControllers = [];
  final List<TextEditingController> _weightControllers = [];
  final List<String> _criteriaTypes = [];

  final List<TextEditingController> _alternativeControllers = [];
  final List<List<TextEditingController>> _valueControllers = [];

  List<Criteria> criteriaList = [];
  List<Alternative> alternatives = [];
  List<Map<String, dynamic>> results = [];
  bool _showResults = false;

  // Controllers untuk judul dan deskripsi
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeDefaultData();
  }

  void _initializeDefaultData() {
    // Initialize dengan 3 kriteria default
    for (int i = 0; i < 3; i++) {
      _criteriaControllers.add(TextEditingController());
      _weightControllers.add(TextEditingController());
      _criteriaTypes.add('benefit');
    }

    // Initialize dengan 3 alternatif default
    for (int i = 0; i < 3; i++) {
      _alternativeControllers.add(TextEditingController());
      List<TextEditingController> row = [];
      for (int j = 0; j < 3; j++) {
        row.add(TextEditingController());
      }
      _valueControllers.add(row);
    }
  }

  void _addCriteria() {
    setState(() {
      _criteriaControllers.add(TextEditingController());
      _weightControllers.add(TextEditingController());
      _criteriaTypes.add('benefit');

      // Tambah kolom nilai untuk setiap alternatif
      for (int i = 0; i < _valueControllers.length; i++) {
        _valueControllers[i].add(TextEditingController());
      }
    });
  }

  void _removeCriteria(int index) {
    if (_criteriaControllers.length > 1) {
      setState(() {
        _criteriaControllers[index].dispose();
        _weightControllers[index].dispose();
        _criteriaControllers.removeAt(index);
        _weightControllers.removeAt(index);
        _criteriaTypes.removeAt(index);

        // Hapus kolom nilai untuk setiap alternatif
        for (int i = 0; i < _valueControllers.length; i++) {
          _valueControllers[i][index].dispose();
          _valueControllers[i].removeAt(index);
        }
      });
    }
  }

  void _addAlternative() {
    setState(() {
      _alternativeControllers.add(TextEditingController());
      List<TextEditingController> row = [];
      for (int j = 0; j < _criteriaControllers.length; j++) {
        row.add(TextEditingController());
      }
      _valueControllers.add(row);
    });
  }

  void _removeAlternative(int index) {
    if (_alternativeControllers.length > 1) {
      setState(() {
        _alternativeControllers[index].dispose();
        for (var controller in _valueControllers[index]) {
          controller.dispose();
        }
        _alternativeControllers.removeAt(index);
        _valueControllers.removeAt(index);
      });
    }
  }

  void _calculateSMART() {
    // Validasi input
    if (!_validateInput()) {
      return;
    }

    // Build criteria list
    criteriaList.clear();
    for (int i = 0; i < _criteriaControllers.length; i++) {
      if (_criteriaControllers[i].text.isNotEmpty &&
          _weightControllers[i].text.isNotEmpty) {
        criteriaList.add(Criteria(
          name: _criteriaControllers[i].text,
          weight: double.tryParse(_weightControllers[i].text) ?? 0.0,
          type: _criteriaTypes[i],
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

      // AUTO SAVE TO FIRESTORE
      Future.delayed(Duration.zero, () async {
        try {
          // Prepare ratings data
          Map<String, Map<String, double>> ratings = {};
          for (int i = 0; i < criteriaList.length; i++) {
            final cName =
                criteriaList[i].name.isNotEmpty ? criteriaList[i].name : '';
            if (cName.isEmpty) continue;
            ratings[cName] = {};
            for (int j = 0; j < alternatives.length; j++) {
              final aName =
                  alternatives[j].name.isNotEmpty ? alternatives[j].name : '';
              if (aName.isEmpty) continue;
              ratings[cName]![aName] = alternatives[j].values[i];
            }
          }

          // Prepare results data
          Map<String, double> resultsMap = {};
          for (var result in results) {
            final alt = result['alternative'] ?? '';
            if (alt is String && alt.isNotEmpty) {
              resultsMap[alt] = result['total_score'];
            }
          }

          await _firestoreService.saveSmartDecision(
            title:
                _titleController.text.isNotEmpty ? _titleController.text : '',
            description: _descriptionController.text.isNotEmpty
                ? _descriptionController.text
                : '',
            criteria: criteriaList,
            alternatives: alternatives,
            ratings: ratings,
            results: resultsMap,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Data otomatis tersimpan ke Cloud Firestore!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            _showErrorDialog('Error auto-save: $e');
          }
        }
      });

      // Scroll to results
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Scroll to bottom to show results
        if (context.mounted) {
          // Results will be visible after setState
        }
      });
    }
  }

  bool _validateInput() {
    // Validasi kriteria
    for (int i = 0; i < _criteriaControllers.length; i++) {
      if (_criteriaControllers[i].text.isEmpty) {
        _showErrorDialog('Kriteria ${i + 1} tidak boleh kosong');
        return false;
      }
      if (_weightControllers[i].text.isEmpty) {
        _showErrorDialog(
            'Bobot untuk ${_criteriaControllers[i].text} tidak boleh kosong');
        return false;
      }
      double? weight = double.tryParse(_weightControllers[i].text);
      if (weight == null || weight <= 0) {
        _showErrorDialog('Bobot harus berupa angka positif');
        return false;
      }
    }

    // Validasi total bobot
    double totalWeight = 0;
    for (var controller in _weightControllers) {
      totalWeight += double.tryParse(controller.text) ?? 0;
    }
    if ((totalWeight - 1.0).abs() > 0.01) {
      _showErrorDialog(
          'Total bobot harus sama dengan 1.0 (saat ini: ${totalWeight.toStringAsFixed(2)})');
      return false;
    }

    // Validasi alternatif
    for (int i = 0; i < _alternativeControllers.length; i++) {
      if (_alternativeControllers[i].text.isEmpty) {
        _showErrorDialog('Alternatif ${i + 1} tidak boleh kosong');
        return false;
      }
      for (int j = 0; j < _valueControllers[i].length; j++) {
        if (_valueControllers[i][j].text.isEmpty) {
          _showErrorDialog(
              'Nilai untuk ${_alternativeControllers[i].text} pada kriteria ${_criteriaControllers[j].text} tidak boleh kosong');
          return false;
        }
        double? value = double.tryParse(_valueControllers[i][j].text);
        if (value == null) {
          _showErrorDialog('Nilai harus berupa angka');
          return false;
        }
      }
    }

    return true;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _clearAllData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Data'),
        content: const Text('Apakah Anda yakin ingin menghapus semua data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // Clear all data
                _titleController.clear();
                _descriptionController.clear();
                for (var controller in _criteriaControllers) {
                  controller.clear();
                }
                for (var controller in _weightControllers) {
                  controller.clear();
                }
                for (var controller in _alternativeControllers) {
                  controller.clear();
                }
                for (var row in _valueControllers) {
                  for (var controller in row) {
                    controller.clear();
                  }
                }
                _showResults = false;
              });
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveToDatabase() async {
    if (_titleController.text.trim().isEmpty) {
      _showErrorDialog('Judul keputusan tidak boleh kosong');
      return;
    }

    // Validasi kriteria
    for (var c in criteriaList) {
      if (c.name.trim().isEmpty) {
        _showErrorDialog('Nama kriteria tidak boleh kosong');
        return;
      }
    }

    // Validasi alternatif
    for (var a in alternatives) {
      if (a.name.trim().isEmpty) {
        _showErrorDialog('Nama alternatif tidak boleh kosong');
        return;
      }
    }

    if (!_showResults) {
      _showErrorDialog('Harap hitung hasil SMART terlebih dahulu');
      return;
    }

    try {
      // Prepare ratings data
      Map<String, Map<String, double>> ratings = {};
      for (int i = 0; i < criteriaList.length; i++) {
        final cName = criteriaList[i].name;
        if (cName.isEmpty) continue;
        ratings[cName] = {};
        for (int j = 0; j < alternatives.length; j++) {
          final aName = alternatives[j].name;
          if (aName.isEmpty) continue;
          ratings[cName]![aName] = alternatives[j].values[i];
        }
      }

      // Prepare results data
      Map<String, double> resultsMap = {};
      for (var result in results) {
        resultsMap[result['alternative']] = result['total_score'];
      }

      // Save to Firestore
      await _firestoreService.saveSmartDecision(
        title: _titleController.text,
        description: _descriptionController.text,
        criteria: criteriaList,
        alternatives: alternatives,
        ratings: ratings,
        results: resultsMap,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Keputusan berhasil disimpan ke Cloud Firestore!'),
            backgroundColor: Colors.green,
          ),
        );
        // Clear form after successful save
        _clearAllData();

        // Navigasi ke halaman History/Riwayat
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HistoryScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error: $e');
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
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
        title: const Text('Input Data Manual'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearAllData,
            tooltip: 'Hapus Semua Data',
          ),
        ],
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
                    'Input Data Manual',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Masukkan kriteria, bobot, dan nilai alternatif secara manual',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Decision Info Section
            _buildSectionTitle('Informasi Keputusan'),
            const SizedBox(height: 15),
            _buildDecisionInfoSection(),
            const SizedBox(height: 30),

            // Criteria Section
            _buildSectionTitle('Kriteria dan Bobot'),
            const SizedBox(height: 15),
            _buildCriteriaSection(),
            const SizedBox(height: 30),

            // Alternatives Section
            _buildSectionTitle('Alternatif dan Nilai'),
            const SizedBox(height: 15),
            _buildAlternativesSection(),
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
              _buildResultsSection(),
              const SizedBox(height: 20),
              _buildRecommendationSection(),
              const SizedBox(height: 30),

              // Tombol simpan keputusan dihapus, hanya auto-save yang berjalan
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Judul Keputusan *',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              hintText: 'Contoh: Pemilihan Laptop untuk Kuliah',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Deskripsi (Opsional)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Jelaskan konteks keputusan ini...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),
        ],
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

  Widget _buildCriteriaSection() {
    return Column(
      children: [
        // Header dengan tombol tambah
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daftar Kriteria',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addCriteria,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Kriteria'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // Tabel kriteria
        Container(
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
              // Header tabel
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
                    SizedBox(width: 40), // Space for delete button
                  ],
                ),
              ),
              // Rows kriteria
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
                        child: DropdownButton<String>(
                          value: _criteriaTypes[index],
                          isExpanded: true,
                          underline: Container(),
                          items: const [
                            DropdownMenuItem(
                              value: 'benefit',
                              child: Text('Benefit'),
                            ),
                            DropdownMenuItem(
                              value: 'cost',
                              child: Text('Cost'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _criteriaTypes[index] = value!;
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeCriteria(index),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlternativesSection() {
    return Column(
      children: [
        // Header dengan tombol tambah
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daftar Alternatif',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addAlternative,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Alternatif'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // Tabel alternatif
        Container(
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
              // Header tabel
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
                    const SizedBox(width: 40), // Space for delete button
                  ],
                ),
              ),
              // Rows alternatif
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
                      SizedBox(
                        width: 40,
                        child: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeAlternative(index),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsSection() {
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

  Widget _buildRecommendationSection() {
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
