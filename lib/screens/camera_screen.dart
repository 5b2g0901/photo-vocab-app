import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/screens/saved_words_screen.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';

// 拍照與相簿辨識畫面：下方左側為相簿正方形按鈕，中間為圓形拍照按鈕，並辨識圖中物品翻譯為英文單字
class CameraScreen extends StatefulWidget {
  final List<VocabItem> vocabList;
  final VoidCallback onDataChanged;

  const CameraScreen({
    super.key,
    required this.vocabList,
    required this.onDataChanged,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final FlutterTts _flutterTts = FlutterTts();

  // 字典對照表：將英文辨識標籤對應到中文意思與難度（可依需求擴充）
  static const Map<String, ({String meaning, String category})> _dictionary = {
    'Apple': (meaning: '蘋果 / Táo', category: 'A1'),
    'Banana': (meaning: '香蕉 / Chuối', category: 'A1'),
    'Orange': (meaning: '柳橙 / Cam', category: 'A1'),
    'Flower': (meaning: '花朵 / Hoa', category: 'A1'),
    'Tree': (meaning: '樹木 / Cây', category: 'A1'),
    'Book': (meaning: '書本 / Sách', category: 'A2'),
    'Cup': (meaning: '杯子 / Cái cốc', category: 'A1'),
    'Mug': (meaning: '馬克杯 / Cốc có quai', category: 'A2'),
    'Phone': (meaning: '手機 / Điện thoại', category: 'A1'),
    'Mobile phone': (meaning: '手機 / Điện thoại', category: 'A1'),
    'Chair': (meaning: '椅子 / Cái ghế', category: 'A1'),
    'Table': (meaning: '桌子 / Cái bàn', category: 'A1'),
    'Dog': (meaning: '狗 / Con chó', category: 'A1'),
    'Cat': (meaning: '貓 / Con mèo', category: 'A1'),
    'Shoe': (meaning: '鞋子 / Giày', category: 'A1'),
    'Bottle': (meaning: '瓶子 / Chai', category: 'A2'),
  };

  File? _selectedImage; // 目前拍攝或從相簿選擇的圖片
  bool _isAnalyzing = false; // 是否正在辨識圖片中
  List<VocabItem> _detectedVocab = []; // 本次圖片辨識出的英文單字清單

  @override
  void initState() {
    super.initState();
    _initTts();
    _detectedVocab = widget.vocabList.take(3).toList();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.45);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // 朗讀英文單字發音
  Future<void> _speakWord(String word) async {
    await _flutterTts.stop();
    await _flutterTts.speak(word);
  }

  // 透過相機拍照或從相簿選取圖片（source: camera 或 gallery）
  Future<void> _pickAndAnalyzeImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (pickedFile == null) return;

      final imageFile = File(pickedFile.path);
      setState(() {
        _selectedImage = imageFile;
        _isAnalyzing = true;
      });

      await _recognizeObjects(imageFile);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open image source: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  // 使用 ML Kit 辨識圖片中的物品並轉為英文單字與中文釋義
  Future<void> _recognizeObjects(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final options = ImageLabelerOptions(confidenceThreshold: 0.55);
    final imageLabeler = ImageLabeler(options: options);

    try {
      final List<ImageLabel> labels = await imageLabeler.processImage(inputImage);
      final List<VocabItem> results = [];

      for (final label in labels) {
        final rawText = label.label.trim();
        final matchedKey = _dictionary.keys.firstWhere(
          (k) => k.toLowerCase() == rawText.toLowerCase(),
          orElse: () => '',
        );

        final String englishWord = matchedKey.isNotEmpty ? matchedKey : rawText;
        final String meaning = matchedKey.isNotEmpty
            ? _dictionary[matchedKey]!.meaning
            : '英文單字：$englishWord';
        final String category =
            matchedKey.isNotEmpty ? _dictionary[matchedKey]!.category : 'A2';

        // 避免重複加入相同單字
        final existsInSession = results.any(
          (e) => e.word.toLowerCase() == englishWord.toLowerCase(),
        );
        if (!existsInSession) {
          VocabItem existingItem = widget.vocabList.firstWhere(
            (v) => v.word.toLowerCase() == englishWord.toLowerCase(),
            orElse: () => VocabItem(
              word: englishWord,
              meaning: meaning,
              category: category,
              isStarred: false,
            ),
          );

          // 若主清單尚無此單字，則加入共用單字清單
          final inMainList = widget.vocabList.any(
            (v) => v.word.toLowerCase() == existingItem.word.toLowerCase(),
          );
          if (!inMainList) {
            widget.vocabList.insert(0, existingItem);
          }

          results.add(existingItem);
        }
      }

      if (!mounted) return;
      setState(() {
        _detectedVocab = results.isNotEmpty
            ? results
            : [
                VocabItem(
                  word: 'Object',
                  meaning: '未辨識出明確物品，請換張清晰照片',
                  category: 'A1',
                ),
              ];
      });
      widget.onDataChanged();
    } finally {
      await imageLabeler.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Camera & Scan',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Saved Words',
            icon: const Icon(
              Icons.star_rounded,
              color: AppColors.accent,
              size: 30,
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SavedWordsScreen(vocabList: widget.vocabList),
                ),
              );
              setState(() {});
              widget.onDataChanged();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // 上方內容區：圖片預覽與辨識出的英文單字
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 圖片預覽框
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.45),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _isAnalyzing
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                            ),
                          )
                        : _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.center_focus_weak_rounded,
                                    size: 52,
                                    color: AppColors.accent,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tap center circle to take photo or bottom-left square for gallery',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                  ),
                  const SizedBox(height: 16),

                  // 辨識結果標題
                  const Text(
                    'Detected English Vocabulary',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 英文單字、翻譯與朗讀、收藏按鈕清單
                  ..._detectedVocab.map(
                    (item) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.word,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                Text(
                                  item.meaning,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Pronounce',
                            icon: const Icon(
                              Icons.volume_up_rounded,
                              color: AppColors.accent,
                            ),
                            onPressed: () => _speakWord(item.word),
                          ),
                          IconButton(
                            tooltip: item.isStarred ? 'Unstar' : 'Star',
                            icon: Icon(
                              item.isStarred
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: item.isStarred
                                  ? AppColors.accent
                                  : AppColors.textMuted,
                            ),
                            onPressed: () {
                              setState(() => item.isStarred = !item.isStarred);
                              widget.onDataChanged();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 底部相機操作列：左下角小正方形選相簿，正下方大圓形按鈕拍照
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            color: AppColors.background,
            child: SizedBox(
              height: 80,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 底部左側小正方形：開啟相簿選擇圖片並辨識
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => _pickAndAnalyzeImage(ImageSource.gallery),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.accent,
                            width: 2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.photo_library_rounded,
                                    color: AppColors.accent,
                                    size: 24,
                                  ),
                                  Text(
                                    'Gallery',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),

                  // 底部正中央圓形按鈕：開啟相機拍攝照片並辨識
                  GestureDetector(
                    onTap: () => _pickAndAnalyzeImage(ImageSource.camera),
                    child: Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.cardWhite,
                        border: Border.all(
                          color: AppColors.accent,
                          width: 4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.accent,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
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
    );
  }
}