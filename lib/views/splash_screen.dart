import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:translate_orc_app/controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});

  // ผูก Controller เข้ากับหน้านี้
  final SplashController controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          // ใช้ Obx ครอบเพื่อรับรู้การเปลี่ยนแปลงจากตัวแปร .obs
          child: Obx(
            () => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.g_translate,
                  size: 80,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 32),

                if (!controller.hasError.value) ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                ] else ...[
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                ],

                Text(
                  controller.statusText.value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),

                if (controller.hasError.value) ...[
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed:
                        controller.prepareTranslationModels, // กดให้ลองโหลดใหม่
                    child: const Text('ลองใหม่อีกครั้ง'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
