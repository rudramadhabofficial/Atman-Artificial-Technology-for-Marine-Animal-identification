import 'dart:io';

import 'package:flutter/material.dart';
import 'package:atman/models/fish_result.dart';
import 'package:atman/models/user_model.dart';
import 'package:atman/services/sqlite_service.dart';
import 'package:atman/services/pdf_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SQLiteService _sqliteService = SQLiteService();
  List<FishResult> _fishResults = [];
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = await _sqliteService.getUser();
    final results = await _sqliteService.getFishResults();
    setState(() {
      _currentUser = user;
      _fishResults = results;
    });
  }

  Future<void> _uploadToMarket(FishResult result) async {
    if (_currentUser == null) return;

    if (result.uploadedToMarket) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Already uploaded to market')),
      );
      return;
    }

    final marketListing = {
      'fish_result_id': result.id,
      'user_name': _currentUser!.name,
      'user_contact': _currentUser!.contact,
      'user_address': _currentUser!.address,
      'species': result.species,
      'count': result.count,
      'individual_weight': result.individualWeight,
      'total_weight': result.totalWeight,
      'health_status': result.healthStatus,
      'image_path': result.imagePath,
      'listed_at': DateTime.now().toIso8601String(),
    };

    await _sqliteService.insertMarketListing(marketListing);
    
    // Update the fish result as uploaded
    result.uploadedToMarket = true;
    await _sqliteService.updateFishResult(result);

    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Successfully uploaded to market')),
    );
  }

  Future<void> _exportToPDF() async {
    if (_fishResults.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data to export')),
      );
      return;
    }

    try {
      await PDFService.generateAndSharePDF(_fishResults);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: _exportToPDF,
            tooltip: 'Export to PDF',
          ),
        ],
      ),
      body: _fishResults.isEmpty
          ? const Center(
              child: Text(
                'No analysis results yet',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.blue.shade900),
                  columns: const [
                    DataColumn(label: Text('Image', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Species', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Count', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Confidence', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Weight', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Health', style: TextStyle(color: Colors.white))),
                    DataColumn(label: Text('Action', style: TextStyle(color: Colors.white))),
                  ],
                  rows: _fishResults.map((result) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: FileImage(File(result.imagePath)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(result.species, style: const TextStyle(color: Colors.white))),
                        DataCell(Text(result.count.toString(), style: const TextStyle(color: Colors.white))),
                        DataCell(Text('${result.confidence.toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white))),
                        DataCell(Text('${result.totalWeight.toStringAsFixed(1)}g', style: const TextStyle(color: Colors.white))),
                        DataCell(
                          Text(
                            result.healthStatus,
                            style: TextStyle(
                              color: result.healthStatus.toLowerCase().contains('fresh') ? Colors.green : Colors.red,
                            ),
                          ),
                        ),
                        DataCell(
                          ElevatedButton(
                            onPressed: result.uploadedToMarket ? null : () => _uploadToMarket(result),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: result.uploadedToMarket ? Colors.grey : Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            child: Text(
                              result.uploadedToMarket ? 'Uploaded' : 'Upload',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
    );
  }
}