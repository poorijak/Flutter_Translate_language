import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/translator_controller.dart';

class MainTranslatorScreen extends StatelessWidget {
  const MainTranslatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TranslatorController controller = Get.put(TranslatorController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Translator'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          // Camera Preview
          Obx(() => controller.isCameraInitialized.value
              ? SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: CameraPreview(controller.cameraController!),
                )
              : const Center(child: CircularProgressIndicator())),

          // Results Overlay
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() => Text(
                        controller.isProcessing.value
                            ? "กำลังประมวลผล..."
                            : controller.translatedText.value.isEmpty
                                ? "กดปุ่มเพื่อแปลภาษา"
                                : controller.translatedText.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      )),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: controller.captureAndTranslate,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("ถ่ายภาพและแปล"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
