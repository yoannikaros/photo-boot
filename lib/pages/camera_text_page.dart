import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_fonts/google_fonts.dart';
import 'camera_template_page.dart';

class CameraTextPage extends StatefulWidget {
  const CameraTextPage({super.key});

  @override
  State<CameraTextPage> createState() => _CameraTextPageState();
}

class _CameraTextPageState extends State<CameraTextPage> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isFrontCamera = true;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        // Cari kamera depan terlebih dahulu
        CameraDescription? frontCamera;
        for (var camera in _cameras!) {
          if (camera.lensDirection == CameraLensDirection.front) {
            frontCamera = camera;
            break;
          }
        }
        
        // Jika tidak ada kamera depan, gunakan kamera pertama yang tersedia
        final selectedCamera = frontCamera ?? _cameras!.first;
        
        _controller = CameraController(
          selectedCamera,
          ResolutionPreset.medium,
          enableAudio: false,
        );

        await _controller!.initialize();
        
        if (mounted) {
          setState(() {
            _isInitialized = true;
            _isFrontCamera = selectedCamera.lensDirection == CameraLensDirection.front;
          });
        }
      }
    } catch (e) {
      debugPrint('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth > 600;
    
    // Responsive sizing for tablet
    final logoSize = isTablet ? 60.0 : 50.0;
    final containerMargin = isTablet ? 32.0 : 16.0;
    final containerPadding = isTablet ? 32.0 : 16.0;
    final buttonPadding = isTablet ? 24.0 : 20.0;
    final fontSize = isTablet ? 32.0 : 28.0;
    final borderRadius = isTablet ? 24.0 : 20.0;
    final buttonBorderRadius = isTablet ? 20.0 : 16.0;
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg.png'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main content with responsive layout
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? screenWidth * 0.08 : 16,
                  vertical: isTablet ? screenHeight * 0.05 : 16,
                ),
                child: Row(
                  children: [
                    // Bagian Kiri - Kamera
                    Expanded(
                      flex: isTablet ? 3 : 1, // More space for camera on tablet
                      child: Container(
                        margin: EdgeInsets.all(containerMargin),
                        constraints: BoxConstraints(
                          maxHeight: isTablet ? screenHeight * 0.7 : double.infinity,
                          maxWidth: isTablet ? screenWidth * 0.5 : double.infinity,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(borderRadius),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: isTablet ? 25 : 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(borderRadius),
                          child: _buildCameraPreview(),
                        ),
                      ),
                    ),
                    
                    // Bagian Kanan - Tombol CLICK TO START
                    Expanded(
                      flex: isTablet ? 2 : 1, // Less space for button on tablet
                      child: Container(
                        padding: EdgeInsets.all(containerPadding),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Tombol CLICK TO START
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const CameraTemplatePage(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: buttonPadding * 1.5,
                                  vertical: buttonPadding,
                                ),
                                constraints: BoxConstraints(
                                  maxWidth: isTablet ? 300 : double.infinity,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(buttonBorderRadius),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.2),
                                      blurRadius: isTablet ? 20 : 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'CLICK TO START',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.jersey10(
                                    fontSize: fontSize,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                    letterSpacing: isTablet ? 3 : 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Simple Logo Header with responsive positioning
              Positioned(
                top: isTablet ? 40 : 30,
                left: isTablet ? 40 : 25,
                child: Image.asset(
                  'assets/images/logo.png',
                  height: logoSize,
                  width: logoSize,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isInitialized || _controller == null) {
      return Container(
        color: Colors.grey[300],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Initializing Camera...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = MediaQuery.of(context).size.width > 600;
        final overlayTop = isTablet ? 16.0 : 10.0;
        final overlayLeft = isTablet ? 16.0 : 10.0;
        final iconSize = isTablet ? 20.0 : 16.0;
        final textSize = isTablet ? 14.0 : 12.0;
        final overlayPadding = isTablet ? 16.0 : 12.0;
        
        return Stack(
          fit: StackFit.expand,
          children: [
            // Menggunakan AspectRatio untuk memastikan tampilan kamera normal
            Center(
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: CameraPreview(_controller!),
              ),
            ),
            
            // Overlay dengan informasi kamera - responsive positioning
            Positioned(
              top: overlayTop,
              left: overlayLeft,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: overlayPadding,
                  vertical: overlayPadding * 0.5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(isTablet ? 24 : 20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isFrontCamera ? Icons.camera_front : Icons.camera_rear,
                      color: Colors.white,
                      size: iconSize,
                    ),
                    SizedBox(width: isTablet ? 8 : 6),
                    Text(
                      _isFrontCamera ? 'Front' : 'Back',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: textSize,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}