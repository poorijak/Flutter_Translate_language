import 'package:get/get.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:translate_orc_app/views/main_translator_screen.dart';

class SplashController extends GetxController {
  final modelMananger = OnDeviceTranslatorModelManager();

  RxString statusText = "กำลังเตรียมความพร้อม...".obs;
  RxBool hasError = false.obs;

  @override
  void onReady() {
    super.onReady();

    prepareTranslationModels();
  }

  Future<void> prepareTranslationModels() async {
    hasError.value = false;
    try {
      await _checkAndDownloadModel(TranslateLanguage.english, 'อังกฤษ');
      await _checkAndDownloadModel(TranslateLanguage.thai, 'ไทย');
      statusText.value = 'พร้อมใช้งาน!';
      await Future.delayed(const Duration(milliseconds: 500));

      // นำทางไปหน้าหลักและเคลียร์หน้า Splash ออกจาก Stack
      Get.offAll(() => const MainTranslatorScreen());
    } catch (e) {
      statusText.value = 'เกิดข้อผิดพลาด:\n$e';
      hasError.value = true;
    }
  }

  Future<void> _checkAndDownloadModel(
    TranslateLanguage language,
    String languageName,
  ) async {
    bool isThaiReady = await modelMananger.isModelDownloaded("th");

    if (!isThaiReady) {
      statusText.value = "กำลังดาวโหลด $languageName...";
      final downloadSuccess = await modelMananger.downloadModel(
        language.bcpCode,
      );

      if (!downloadSuccess) {
        throw Exception("ไม่สามารถดาวโหลดภาษา$languageName ได้");
      }
    }
  }
}
