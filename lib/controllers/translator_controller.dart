import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:permission_handler/permission_handler.dart';

class TranslatorController extends GetxController {
  CameraController? cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer();
  late OnDeviceTranslator _onDeviceTranslator;
  
  RxBool isCameraInitialized = false.obs;
  RxString translatedText = "".obs;
  RxBool isProcessing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeTranslator();
    _initCamera();
  }

  void _initializeTranslator() {
    _onDeviceTranslator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.thai,
    );
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        cameraController = CameraController(
          cameras[0],
          ResolutionPreset.medium,
          enableAudio: false,
        );
        
        await cameraController!.initialize();
        isCameraInitialized.value = true;
        
        // Start image stream for real-time recognition (optional)
        // For now, we might trigger manually or use a timer to avoid overloading
      }
    }
  }

  Future<void> processImage(CameraImage image) async {
    if (isProcessing.value) return;
    isProcessing.value = true;

    try {
      final inputImage = _convertCameraImage(image);
      if (inputImage == null) return;

      final recognizedText = await _textRecognizer.processImage(inputImage);
      if (recognizedText.text.trim().isNotEmpty) {
        final translation = await _onDeviceTranslator.translateText(recognizedText.text);
        translatedText.value = translation;
      }
    } catch (e) {
      print("Error processing image: $e");
    } finally {
      isProcessing.value = false;
    }
  }

  // Note: Conversion from CameraImage to InputImage is complex and platform-specific
  // For simplicity, we can provide a button to "Capture and Translate" or use a helper
  
  Future<void> captureAndTranslate() async {
    if (cameraController == null || !cameraController!.value.isInitialized) return;
    if (isProcessing.value) return;
    
    isProcessing.value = true;
    try {
      final XFile image = await cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(image.path);
      
      final recognizedText = await _textRecognizer.processImage(inputImage);
      if (recognizedText.text.trim().isNotEmpty) {
        final translation = await _onDeviceTranslator.translateText(recognizedText.text);
        translatedText.value = translation;
      } else {
        translatedText.value = "ไม่พบข้อความในภาพ";
      }
    } catch (e) {
      translatedText.value = "เกิดข้อผิดพลาด: $e";
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    _textRecognizer.close();
    _onDeviceTranslator.close();
    super.onClose();
  }

  InputImage? _convertCameraImage(CameraImage image) {
    // This requires detailed implementation of metadata and bytes conversion
    // Usually handled by a utility or specific library for ML Kit
    return null; 
  }
}
