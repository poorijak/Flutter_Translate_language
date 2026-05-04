import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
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

          // Top UI: Language Selectors
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.black.withOpacity(0.5),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildLanguageDropdown(
                        selected: controller.sourceLang,
                        onChanged: (val) => controller.sourceLang.value = val!,
                      ),
                      const Icon(Icons.arrow_forward, color: Colors.white),
                      _buildLanguageDropdown(
                        selected: controller.targetLang,
                        onChanged: (val) => controller.targetLang.value = val!,
                      ),
                    ],
                  ),
                  Obx(() => controller.isDownloading.value
                      ? const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: LinearProgressIndicator(),
                        )
                      : const SizedBox.shrink()),
                ],
              ),
            ),
          ),

          // Bottom UI: Action Buttons
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Obx(() {
                final bool isDisabled = controller.isDownloading.value || controller.isProcessing.value;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Gallery Button
                    IconButton(
                      onPressed: isDisabled ? null : controller.pickImage,
                      icon: const Icon(Icons.photo_library, size: 32),
                      color: Colors.white,
                    ),
                    // Capture Button
                    FloatingActionButton(
                      onPressed: isDisabled ? null : controller.captureAndProcess,
                      backgroundColor: isDisabled ? Colors.grey : Colors.blueAccent,
                      child: const Icon(Icons.camera_alt, size: 32, color: Colors.white),
                    ),
                    // Placeholder for balance
                    const SizedBox(width: 48),
                  ],
                );
              }),
            ),
          ),

          // Global Processing Indicator
          Obx(() => controller.isProcessing.value
              ? Container(
                  color: Colors.black45,
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text("กำลังประมวลผล...", style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildLanguageDropdown({
    required Rx<TranslateLanguage> selected,
    required ValueChanged<TranslateLanguage?> onChanged,
  }) {
    return Obx(() => DropdownButton<TranslateLanguage>(
          value: selected.value,
          dropdownColor: Colors.black87,
          style: const TextStyle(color: Colors.white),
          items: TranslateLanguage.values.map((lang) {
            return DropdownMenuItem(
              value: lang,
              child: Text(lang.name.toUpperCase()),
            );
          }).toList(),
          onChanged: onChanged,
          underline: const SizedBox(),
        ));
  }
}
