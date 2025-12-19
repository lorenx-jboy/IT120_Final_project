import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


import '../../core/models/detection_record.dart';
import '../../core/services/detection_storage_service.dart';
import '../../core/services/jersey_classifier_service.dart';
import '../detection/detection_result_page.dart';

class CameraDetectionPage extends StatefulWidget {
  const CameraDetectionPage({
    super.key,
    this.selectedClassIndex,
    this.selectedClassName,
  });

  final int? selectedClassIndex;
  final String? selectedClassName;

  @override
  State<CameraDetectionPage> createState() => _CameraDetectionPageState();
}

class _CameraDetectionPageState extends State<CameraDetectionPage>
    with TickerProviderStateMixin {
  late CameraController _cameraController;
  final JerseyClassifierService _classifier = JerseyClassifierService.instance;

  bool _isCameraInitialized = false;
  bool _isProcessingFrame = false;
  bool _isCapturing = false;
  String _errorMessage = '';
  String _detectedClass = 'Ready to scan';
  double _confidence = 0;
  List<double>? _smoothedScores;
  
  // Frame skipping variables (optimized for better performance)
  int _frameSkipCount = 0;
  static const int _frameSkipInterval = 2; // Process every Nth frame (increased frequency)
  static const double _smoothingFactor = 0.4; // For exponential moving average (smoother results)

  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      // Pre-load the model
      await _classifier.ensureModelLoaded();

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _errorMessage = 'No cameras found');
        return;
      }

      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      // Configure camera for optimal focus
      try {
        // Configure camera for optimal focus
        await _cameraController.setFocusMode(FocusMode.auto);
        await _cameraController.setFlashMode(FlashMode.off);
      } catch (e) {
        // Ignore focus settings errors, continue with default settings
        debugPrint('Could not set camera focus mode: $e');
      }

      await _cameraController.initialize();

      if (!mounted) return;

      // Start streaming images for real-time detection
      _cameraController.startImageStream(_processCameraFrame);

      setState(() => _isCameraInitialized = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Camera error: $e');
    }
  }

  void _processCameraFrame(CameraImage cameraImage) {
    // Skip frames to reduce processing load
    _frameSkipCount++;
    if (_frameSkipCount < _frameSkipInterval) return;
    _frameSkipCount = 0;

    // Don't process if already processing or capturing
    if (_isProcessingFrame || _isCapturing) return;
    _isProcessingFrame = true;

    // Run inference synchronously on this frame
    final result = _classifier.classifyCameraImage(cameraImage);

    if (result != null && mounted) {
      final scores = result.scores;

      // Initialize or update smoothed scores with exponential moving average
      if (_smoothedScores == null || _smoothedScores!.length != scores.length) {
        _smoothedScores = List<double>.from(scores);
      } else {
        for (int i = 0; i < scores.length; i++) {
          _smoothedScores![i] = _smoothingFactor * scores[i] +
              (1 - _smoothingFactor) * _smoothedScores![i];
        }
      }


      final labels = _classifier.labels;
      final displayLabel = result.topIndex < labels.length
          ? _classifier.cleanLabel(labels[result.topIndex])
          : 'Unknown';

      setState(() {
        _detectedClass = displayLabel;
        _confidence = result.topConfidence * 100;
      });
    }

    _isProcessingFrame = false;
  }

  Future<void> _captureAndNavigate() async {
    if (_isCapturing || !_isCameraInitialized) {
      return;
    }

    if (widget.selectedClassIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a class from the Home tab before capturing.',
          ),
        ),
      );
      return;
    }

    setState(() => _isCapturing = true);

    try {
      // Take picture
      final xFile = await _cameraController.takePicture();
      final file = File(xFile.path);

      // Run inference on captured image for accurate result
      final result = await _classifier.classifyImage(file);

      if (!mounted) return;

      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to classify image')),
        );
        setState(() => _isCapturing = false);
        return;
      }

      final labels = _classifier.labels;
      for (int i = 0; i < result.scores.length; i++) {
        final label = i < labels.length
            ? _classifier.cleanLabel(labels[i])
            : 'Class $i';
        debugPrint(
          '$i: $label -> ${result.scores[i].toStringAsFixed(3)}',
        );
      }

      if (result.topConfidence < 0.6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No known firearm detected. Please ensure the firearm fills the frame and try again.',
            ),
          ),
        );
        setState(() {
          _isCapturing = false;
          _detectedClass = 'No firearm detected';
          _confidence = 0;

        });
        return;
      }

      final cleanLabel = _classifier.cleanLabel(result.topLabel);

      // Save detection record
      final groundTruthClass = widget.selectedClassName ?? 'Unknown';
      final groundTruthIndex = widget.selectedClassIndex ?? -1;

      final record = DetectionRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        groundTruthClass: groundTruthClass,
        groundTruthIndex: groundTruthIndex,
        predictedClass: cleanLabel,
        predictedIndex: result.topIndex,
        confidence: result.topConfidence,
        scores: result.scores,
      );

      await DetectionStorageService.instance.saveRecord(record);

      final selectedIndex = widget.selectedClassIndex ?? -1;
      if (result.topIndex != selectedIndex) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Detected firearm does not match the selected class. Please retake with the correct firearm.',
            ),
          ),
        );
        setState(() {
          _isCapturing = false;
          _detectedClass = 'No firearm detected';
          _confidence = 0;

        });
        return;
      }

      // Update overlay with this result (shown when user comes back)
      setState(() {
        _detectedClass = cleanLabel;
        _confidence = result.topConfidence * 100;

      });

      // Navigate to result page
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetectionResultPage(
            detectedClassName: cleanLabel,
            confidence: result.topConfidence * 100,
            scores: result.scores,
            recordId: record.id,
          ),
        ),
      );

      if (mounted) {
        setState(() => _isCapturing = false);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isCapturing) return;

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile == null) return;

      setState(() => _isCapturing = true);

      final imageFile = File(pickedFile.path);
      final result = await _classifier.classifyImage(imageFile);

      if (!mounted) return;

      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to classify image')),
        );
        setState(() => _isCapturing = false);
        return;
      }

      if (result.topConfidence < 0.6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No known firearm detected in the image. Please try another image.',
            ),
          ),
        );
        setState(() {
          _isCapturing = false;
          _detectedClass = 'No firearm detected';
          _confidence = 0;

        });
        return;
      }

      final cleanLabel = _classifier.cleanLabel(result.topLabel);

      // Save detection record
      final groundTruthClass = widget.selectedClassName ?? 'Unknown';
      final groundTruthIndex = widget.selectedClassIndex ?? -1;

      final record = DetectionRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        groundTruthClass: groundTruthClass,
        groundTruthIndex: groundTruthIndex,
        predictedClass: cleanLabel,
        predictedIndex: result.topIndex,
        confidence: result.topConfidence,
        scores: result.scores,
      );

      await DetectionStorageService.instance.saveRecord(record);

      final selectedIndex = widget.selectedClassIndex ?? -1;
      if (result.topIndex != selectedIndex) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Detected firearm does not match the selected class. Please try another image.',
            ),
          ),
        );
        setState(() {
          _isCapturing = false;
          _detectedClass = 'No firearm detected';
          _confidence = 0;

        });
        return;
      }

      // Update overlay with this result
      setState(() {
        _detectedClass = cleanLabel;
        _confidence = result.topConfidence * 100;

      });

      // Navigate to result page
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetectionResultPage(
            detectedClassName: cleanLabel,
            confidence: result.topConfidence * 100,
            scores: result.scores,
            recordId: record.id,
          ),
        ),
      );

      if (mounted) {
        setState(() => _isCapturing = false);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() => _isCapturing = false);
    }
  }

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  Color _getConfidenceColor() {
    if (_confidence >= 70) return Colors.green;
    if (_confidence >= 40) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.selectedClassName ?? 
        'Class ${(widget.selectedClassIndex ?? 0) + 1}';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Preview
          Positioned.fill(
            child: _buildCameraPreview(),
          ),

          // Detection frame overlay
          Positioned.fill(
            child: Center(
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: Container(
                  margin: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: _getConfidenceColor().withValues(alpha: 0.9),
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top bar with ground truth
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          _buildTopBar(displayName),
                          const Spacer(),
                          _buildDetectionOverlay(),
                          _buildBottomControls(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_errorMessage.isNotEmpty) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _errorMessage,
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    if (!_isCameraInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text(
                'Loading camera & model...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: CameraPreview(_cameraController),
      ),
    );
  }

  Widget _buildTopBar(String displayName) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          // Constrain column width to prevent overflow
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Column(
              children: [
                const Text(
                  'GROUND TRUTH',
                  style: TextStyle(
                    color: Colors.white70, 
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: Colors.green, size: 8),
                SizedBox(width: 6),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectionOverlay() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getConfidenceColor().withValues(alpha: 0.7),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ground truth display with image
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Firearm image
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _buildFirearmImage(widget.selectedClassName),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LOOKING FOR:',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      // Constrain text to prevent overflow
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: Text(
                          widget.selectedClassName ?? 
                              'Class ${(widget.selectedClassIndex ?? 0) + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Simple detection status
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(
                  _detectedClass != 'Ready to scan' 
                      ? Icons.gps_fixed 
                      : Icons.search,
                  color: _getConfidenceColor(),
                  size: 24,
                ),
                const SizedBox(height: 8),
                // Constrain detection text to prevent overflow
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(
                    _detectedClass,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
                if (_confidence > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${_confidence.toStringAsFixed(1)}% confidence',
                    style: TextStyle(
                      color: _getConfidenceColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'CAPTURE PHOTO OR UPLOAD FROM GALLERY',
            style: TextStyle(
              color: Colors.white70, 
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          // Constrain row height to prevent overflow
          SizedBox(
            height: 80, // Fixed height to prevent overflow
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gallery button
                GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Camera capture button
                GestureDetector(
                  onTap: _captureAndNavigate,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          _getConfidenceColor(),
                          _getConfidenceColor().withValues(alpha: 0.7),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _getConfidenceColor().withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: _isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 3,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                  ),
                ),
                const SizedBox(width: 24),
                // Placeholder for symmetry (or could add flash toggle)
                const SizedBox(width: 56, height: 56),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Helper method to build firearm image with proper filename mapping
  Widget _buildFirearmImage(String? className) {
    if (className == null) {
      return const Icon(
        Icons.question_mark,
        color: Colors.white,
        size: 24,
      );
    }

    // Create a map of class names to their actual file names
    final fileNameMap = <String, String>{
      'AK-47': 'AK-47.jpg',
      'Delton Sierra 316': 'Delton Sierra 316H 5.56mm Semi.png',
      'FN Minimi M249': 'FN Minimi_M249 light machine gun.png',
      'Glock 17': 'Glock-17.png',
      'H&K MP5 K-PDW': 'H&K MP5 K-PDW _ Umarex USA.png',
      'Heckler & Koch HK416': 'Heckler & Koch H&K HK416 A5 Sportsline.png',
      'Model 870 Wingmaster': 'Model 870 Wingmaster _ Remington.png',
      'Remington 700': 'Remington 700.png',
      'Revolver Smith & Wesson': 'Revolver — Smith & Wesson Model 10.png',
      'Steyr AUG': 'Steyr AUG.png',
    };

    final fileName = fileNameMap[className];
    
    if (fileName == null) {
      return const Icon(
        Icons.image_not_supported,
        color: Colors.white,
        size: 24,
      );
    }

    return Image.asset(
      'assets/images/$fileName',
      width: 50,
      height: 50,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to icon if image fails to load
        return const Icon(
          Icons.image_not_supported,
          color: Colors.white,
          size: 24,
        );
      },
    );
  }
}
