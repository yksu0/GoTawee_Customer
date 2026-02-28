import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';

enum VerificationStep { intro, idUpload, selfie, processing, success }

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  
  VerificationStep _currentStep = VerificationStep.intro;
  String _selectedIdType = 'drivers-license';
  File? _idImage;
  File? _selfieImage;
  bool _showHelpModal = false;
  int _processingStepIndex = 0;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<Map<String, dynamic>> _idTypes = [
    {'type': 'drivers-license', 'title': "Driver's License", 'icon': Icons.credit_card},
    {'type': 'passport', 'title': 'Passport', 'icon': Icons.book},
    {'type': 'national-id', 'title': 'National ID', 'icon': Icons.badge},
  ];

  final List<String> _processingSteps = [
    'Document uploaded',
    'Analyzing ID document',
    'Matching facial features',
    'Finalizing verification',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToStep(VerificationStep step) {
    _animationController.reset();
    setState(() => _currentStep = step);
    _animationController.forward();
  }

  Future<void> _pickIdImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() => _idImage = File(image.path));
    }
  }

  Future<void> _pickSelfieImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    );
    if (image != null) {
      setState(() => _selfieImage = File(image.path));
    }
  }

  void _startProcessing() async {
    _navigateToStep(VerificationStep.processing);
    
    // TODO: Replace with real ID verification API when available.
    // These delays simulate the verification pipeline UI.
    for (int i = 0; i < _processingSteps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        setState(() => _processingStepIndex = i + 1);
      }
    }
    
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      _navigateToStep(VerificationStep.success);
    }
  }

  void _completeVerification() {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: Stack(
        children: [
          _buildBackgroundShapes(),
          SafeArea(
            child: Column(
              children: [
                if (_currentStep != VerificationStep.processing &&
                    _currentStep != VerificationStep.success)
                  _buildHeader(),
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildCurrentStep(),
                  ),
                ),
              ],
            ),
          ),
          if (_showHelpModal) _buildHelpModal(),
        ],
      ),
    );
  }

  Widget _buildBackgroundShapes() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -80,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              color: AppColors.turfGreen.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.amberFlame.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              if (_currentStep == VerificationStep.intro) {
                Navigator.pop(context);
              } else if (_currentStep == VerificationStep.idUpload) {
                _navigateToStep(VerificationStep.intro);
              } else if (_currentStep == VerificationStep.selfie) {
                _navigateToStep(VerificationStep.idUpload);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.evergreen),
            ),
          ),
          Text(
            'Identity Verification',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _showHelpModal = true),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: const Icon(Icons.help_outline, size: 20, color: AppColors.evergreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case VerificationStep.intro:
        return _buildIntroSection();
      case VerificationStep.idUpload:
        return _buildIdUploadSection();
      case VerificationStep.selfie:
        return _buildSelfieSection();
      case VerificationStep.processing:
        return _buildProcessingSection();
      case VerificationStep.success:
        return _buildSuccessSection();
    }
  }

  Widget _buildIntroSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.turfGreen, Color(0xFF1a5f42)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.turfGreen.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.verified_user, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            'Secure Your Account',
            style: GoogleFonts.montserrat(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'To ensure the safety of our community and prevent fraudulent orders, we require identity verification for all users.',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: const Color(0xFF666666),
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildVerificationSteps(),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _navigateToStep(VerificationStep.idUpload),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.turfGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                'Start Verification',
                style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildSecurityNote(),
        ],
      ),
    );
  }

  Widget _buildVerificationSteps() {
    final steps = [
      {'icon': Icons.credit_card, 'title': '1. Upload ID Document', 'desc': 'Take a clear photo of your valid government ID'},
      {'icon': Icons.face, 'title': '2. Facial Recognition', 'desc': 'Take a selfie to verify your identity'},
      {'icon': Icons.check_circle, 'title': '3. Verification Complete', 'desc': 'Start ordering from your favorite restaurants'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: steps.map((step) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.turfGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(step['icon'] as IconData, color: AppColors.turfGreen, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step['title'] as String,
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.evergreen,
                        ),
                      ),
                      Text(
                        step['desc'] as String,
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSecurityNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.turfGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.turfGreen.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.shield, size: 18, color: AppColors.turfGreen),
          const SizedBox(width: 8),
          Text(
            'Your personal information is encrypted and secure',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: AppColors.turfGreen,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdUploadSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upload Your ID',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please upload a clear photo of your government-issued ID',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: const Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 24),
          _buildIdTypeSelector(),
          const SizedBox(height: 24),
          _buildIdUploadArea(),
          const SizedBox(height: 20),
          _buildPhotoTips(),
          const SizedBox(height: 24),
          _buildIdUploadActions(),
        ],
      ),
    );
  }

  Widget _buildIdTypeSelector() {
    return Row(
      children: _idTypes.map((idType) {
        final isSelected = _selectedIdType == idType['type'];
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedIdType = idType['type']),
            child: Container(
              margin: EdgeInsets.only(right: idType != _idTypes.last ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.turfGreen.withValues(alpha: 0.1) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.turfGreen : const Color(0xFFE0E0E0),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    idType['icon'] as IconData,
                    size: 28,
                    color: isSelected ? AppColors.turfGreen : Colors.grey[500],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    idType['title'] as String,
                    style: GoogleFonts.montserrat(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.turfGreen : AppColors.evergreen,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIdUploadArea() {
    if (_idImage != null) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.turfGreen, width: 2),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.turfGreen.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ID Document Preview',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.turfGreen,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _idImage = null),
                    child: Row(
                      children: [
                        const Icon(Icons.refresh, size: 16, color: AppColors.turfGreen),
                        const SizedBox(width: 4),
                        Text(
                          'Retake',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.turfGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
              child: Image.file(
                _idImage!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.image_outlined, size: 56, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Upload ID Photo',
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Take a photo or choose from gallery',
            style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUploadButton(
                icon: Icons.camera_alt,
                label: 'Take Photo',
                onTap: () => _pickIdImage(ImageSource.camera),
              ),
              const SizedBox(width: 12),
              _buildUploadButton(
                icon: Icons.photo_library,
                label: 'Choose from Gallery',
                onTap: () => _pickIdImage(ImageSource.gallery),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.turfGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.turfGreen),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.montserrat(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.turfGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoTips() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.amberFlame.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Photo Tips:',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          _buildTipItem('Ensure all text is clearly readable'),
          _buildTipItem('Avoid glare and shadows'),
          _buildTipItem('Include all corners of the document'),
          _buildTipItem('Use good lighting'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: Color(0xFF666666),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.montserrat(fontSize: 12, color: const Color(0xFF666666)),
          ),
        ],
      ),
    );
  }

  Widget _buildIdUploadActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _navigateToStep(VerificationStep.intro),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.turfGreen,
              side: const BorderSide(color: AppColors.turfGreen),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Back',
              style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _idImage != null ? () => _navigateToStep(VerificationStep.selfie) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.turfGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.turfGreen.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Continue',
                  style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSelfieSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Facial Recognition',
            style: GoogleFonts.montserrat(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Take a selfie to verify your identity',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              color: const Color(0xFF666666),
            ),
          ),
          const SizedBox(height: 24),
          _buildSelfieArea(),
          const SizedBox(height: 20),
          _buildSelfieInstructions(),
          const SizedBox(height: 24),
          _buildSelfieActions(),
        ],
      ),
    );
  }

  Widget _buildSelfieArea() {
    if (_selfieImage != null) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.turfGreen, width: 2),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.turfGreen.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Selfie Preview',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.turfGreen,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _selfieImage = null),
                    child: Row(
                      children: [
                        const Icon(Icons.refresh, size: 16, color: AppColors.turfGreen),
                        const SizedBox(width: 4),
                        Text(
                          'Retake',
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.turfGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
              child: Image.file(
                _selfieImage!,
                height: 280,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.face, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                'Position Your Face',
                style: GoogleFonts.montserrat(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.evergreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Center your face within the frame',
                style: GoogleFonts.montserrat(fontSize: 13, color: Colors.grey[500]),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _pickSelfieImage,
                icon: const Icon(Icons.camera_alt, size: 20),
                label: Text(
                  'Start Camera',
                  style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: FaceOutlinePainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelfieInstructions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions:',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 8),
          _buildTipItem('Look directly at the camera'),
          _buildTipItem('Ensure good lighting on your face'),
          _buildTipItem('Remove glasses or hat if possible'),
          _buildTipItem('Keep your face centered in the frame'),
        ],
      ),
    );
  }

  Widget _buildSelfieActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => _navigateToStep(VerificationStep.idUpload),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.turfGreen,
              side: const BorderSide(color: AppColors.turfGreen),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Back',
              style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _selfieImage != null ? _startProcessing : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.turfGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.turfGreen.withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Submit for Review',
                  style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.check, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingSection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.turfGreen),
                backgroundColor: AppColors.turfGreen.withValues(alpha: 0.2),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Verifying Your Identity',
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.evergreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This may take a few moments...',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: const Color(0xFF666666),
              ),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
                ],
              ),
              child: Column(
                children: List.generate(_processingSteps.length, (index) {
                  final isCompleted = index < _processingStepIndex;
                  final isActive = index == _processingStepIndex;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        if (isCompleted)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.turfGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, size: 14, color: Colors.white),
                          )
                        else if (isActive)
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.turfGreen),
                            ),
                          )
                        else
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                          ),
                        const SizedBox(width: 14),
                        Text(
                          _processingSteps[index],
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            color: isCompleted || isActive
                                ? AppColors.evergreen
                                : Colors.grey[400],
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessSection() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.turfGreen, Color(0xFF1a5f42)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.turfGreen.withValues(alpha: 0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.check, size: 60, color: Colors.white),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Verification Complete!',
              style: GoogleFonts.montserrat(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.evergreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your identity has been successfully verified. You can now start ordering from your favorite restaurants.',
              style: GoogleFonts.montserrat(
                fontSize: 14,
                color: const Color(0xFF666666),
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _completeVerification,
                icon: const Icon(Icons.home, size: 20),
                label: Text(
                  'Start Ordering',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.turfGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpModal() {
    return GestureDetector(
      onTap: () => setState(() => _showHelpModal = false),
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Verification Help',
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.evergreen,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _showHelpModal = false),
                          child: const Icon(Icons.close, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildHelpSection(
                      'Why do I need to verify my identity?',
                      'Identity verification helps us prevent fraudulent accounts and ensures a safe ordering experience for all users.',
                    ),
                    _buildHelpSection(
                      'What documents are accepted?',
                      "• Driver's License\n• Passport\n• National ID Card\n• Government-issued photo ID",
                    ),
                    _buildHelpSection(
                      'How long does verification take?',
                      'Most verifications are completed instantly. In some cases, it may take up to 24 hours for manual review.',
                    ),
                    _buildHelpSection(
                      'Is my information secure?',
                      'Yes, all personal information is encrypted and stored securely. We never share your data with third parties.',
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _showHelpModal = false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.turfGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          'Got it',
                          style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.evergreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: GoogleFonts.montserrat(
              fontSize: 13,
              color: const Color(0xFF666666),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class FaceOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.turfGreen.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.3;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
