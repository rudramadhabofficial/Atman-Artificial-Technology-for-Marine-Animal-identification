import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:atman/models/fish_result.dart';
import 'package:atman/models/user_model.dart';
import 'package:atman/services/gemini_service.dart';
import 'package:atman/services/sqlite_service.dart';
import 'package:atman/pages/dashboard_page.dart';
import 'package:atman/pages/market_page.dart';
import 'package:atman/pages/profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SQLiteService _sqliteService = SQLiteService();
  final GeminiService _geminiService = GeminiService();
  final ImagePicker _imagePicker = ImagePicker();
  
  File? _selectedImage;
  bool _isAnalyzing = false;
  int _currentStep = 0;
  bool? _useOnlineMode;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _sqliteService.getUser();
    setState(() {
      _currentUser = user;
    });
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null || _useOnlineMode == null) return;

    setState(() {
      _isAnalyzing = true;
      _currentStep = 0;
    });

    try {
      // Simulate step-by-step analysis
      for (int i = 1; i <= 4; i++) {
        await Future.delayed(const Duration(seconds: 1));
        setState(() {
          _currentStep = i;
        });
      }

      final response = await _geminiService.analyzeFishImage(_selectedImage!);
      final resultData = _geminiService.parseResponse(response);

      final fishResult = FishResult(
        imagePath: _selectedImage!.path,
        species: resultData['species'],
        count: resultData['count'],
        confidence: resultData['confidence'],
        individualWeight: resultData['individualWeight'],
        totalWeight: resultData['totalWeight'],
        healthStatus: resultData['healthStatus'],
        analyzedAt: DateTime.now(),
      );

      await _sqliteService.insertFishResult(fishResult);

      // Show results
      _showAnalysisResult(fishResult);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analysis failed: $e')),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
        _currentStep = 0;
      });
    }
  }

  void _showAnalysisResult(FishResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Analysis Complete', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildResultRow('Species', result.species),
              _buildResultRow('Count', result.count.toString()),
              _buildResultRow('Confidence', '${result.confidence.toStringAsFixed(1)}%'),
              _buildResultRow('Individual Weight', '${result.individualWeight.toStringAsFixed(1)}g'),
              _buildResultRow('Total Weight', '${result.totalWeight.toStringAsFixed(1)}g'),
              _buildResultRow('Health Status', result.healthStatus),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(color: Color(0xFF2196F3))),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Atman',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Image Input Section
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade300),
              ),
              child: _selectedImage == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.photo_camera, size: 50, color: Colors.blue),
                        const SizedBox(height: 10),
                        const Text('Select or Capture Image', style: TextStyle(color: Colors.white)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _takePhoto,
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Camera'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            ),
                            ElevatedButton.icon(
                              onPressed: _pickImage,
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Gallery'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            ),
                          ],
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    ),
            ),
            const SizedBox(height: 20),

            // Mode Selection
            if (_selectedImage != null && !_isAnalyzing) ...[
              const Text('Select Analysis Mode:', style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildModeButton('Offline', false),
                  _buildModeButton('Online', true),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // Analysis Steps
            if (_isAnalyzing) ...[
              const Text('Analyzing...', style: TextStyle(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 20),
              _buildAnalysisSteps(),
              const SizedBox(height: 20),
            ],

            // Analyze Button
            if (_selectedImage != null && _useOnlineMode != null && !_isAnalyzing)
              ElevatedButton(
                onPressed: _analyzeImage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text('Analyze Fish'),
              ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildModeButton(String label, bool isOnline) {
    return GestureDetector(
      onTap: () => setState(() => _useOnlineMode = isOnline),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: _useOnlineMode == isOnline 
              ? const Color(0xFF2196F3) 
              : Colors.grey[800],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildAnalysisSteps() {
    final steps = _useOnlineMode == true
        ? [
            'AI doing Species Detection',
            'AI doing Species Classification',
            'AI doing Health/Freshness Estimation',
            'AI doing Volume & Weight Estimation',
          ]
        : [
            'Species Detection',
            'Species Classification',
            'Health/Freshness Estimation',
            'Volume & Weight Estimation',
          ];

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _currentStep > index 
                      ? Colors.green 
                      : _currentStep == index + 1 
                          ? Colors.blue 
                          : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step,
                  style: TextStyle(
                    color: _currentStep > index ? Colors.green : Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF1E1E2E),
      selectedItemColor: const Color(0xFF2196F3),
      unselectedItemColor: Colors.white70,
      currentIndex: 0,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.shopping_cart),
          label: 'Market',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
      onTap: (index) {
        if (index == 1) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const MarketPage()));
        } else if (index == 2) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
        }
      },
    );
  }
}