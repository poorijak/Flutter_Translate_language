import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../views/result_screen.dart';

class TranslatorController extends GetxController {
  CameraController? cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer();
  OnDeviceTranslator? _onDeviceTranslator;
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();
  final ImagePicker _picker = ImagePicker();

  RxBool isCameraInitialized = false.obs;
  RxString translatedText = "".obs;
  RxBool isProcessing = false.obs;
  RxBool isDownloading = false.obs;

  // Language Selection
  Rx<TranslateLanguage> sourceLang = TranslateLanguage.english.obs;
  Rx<TranslateLanguage> targetLang = TranslateLanguage.thai.obs;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
    _setupTranslator();
  }

  void _setupTranslator() {
    _onDeviceTranslator?.close();
    _onDeviceTranslator = OnDeviceTranslator(
      sourceLanguage: sourceLang.value,
      targetLanguage: targetLang.value,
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
      }
    }
  }

  Future<bool> _ensureModelDownloaded() async {
    isDownloading.value = true;
    try {
      final sourceOk = await _checkAndDownload(sourceLang.value);
      final targetOk = await _checkAndDownload(targetLang.value);
      return sourceOk && targetOk;
    } finally {
      isDownloading.value = false;
    }
  }

  Future<bool> _checkAndDownload(TranslateLanguage lang) async {
    final isDownloaded = await _modelManager.isModelDownloaded(lang.bcpCode);
    if (!isDownloaded) {
      return await _modelManager.downloadModel(lang.bcpCode);
    }
    return true;
  }

  Future<void> captureAndProcess() async {
    if (isDownloading.value || isProcessing.value) return;

    final modelsReady = await _ensureModelDownloaded();
    if (!modelsReady) return;

    final XFile? image = await cameraController?.takePicture();
    if (image != null) {
      _cropAndTranslate(image.path);
    }
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _cropAndTranslate(image.path);
    }
  }

  Future<void> _cropAndTranslate(String path) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: Colors.blueAccent,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
          statusBarColor:
              Colors.blueAccent, // กำหนดสี Status Bar ให้เป็นสีเดียวกับ Toolbar
          hideBottomControls: false,
        ),
        IOSUiSettings(title: 'Crop Image'),
      ],
    );

    if (croppedFile != null) {
      _translateFile(croppedFile.path);
    }
  }

  Future<void> _translateFile(String path) async {
    isProcessing.value = true;
    try {
      final inputImage = InputImage.fromFilePath(path);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      if (recognizedText.text.trim().isNotEmpty) {
        _setupTranslator(); // Re-init with current languages
        final result = await _onDeviceTranslator!.translateText(
          recognizedText.text,
        );
        translatedText.value = result;
      } else {
        translatedText.value = "ไม่พบข้อความในภาพ";
      }

      Get.to(() => ResultScreen(imagePath: path));
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    _textRecognizer.close();
    _onDeviceTranslator?.close();
    super.onClose();
  }
}
