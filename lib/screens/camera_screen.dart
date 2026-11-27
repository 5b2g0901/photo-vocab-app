import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/screens/saved_words_screen.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';

// 拍照與單字辨識畫面：顯示物件標籤（Tree、Flower、Apple）與可收藏的單字清單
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
  // 模擬拍照動作（後續可在此整合 image_picker 與影像辨識 API）
  void _simulateCapture() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已載入範例辨識結果（Tree、Flower、Apple），可串接相機功能！'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.vocabList.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Camera',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 圖片與辨識標籤預覽區
            Container(
              height: 170,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _DetectedTag(icon: Icons.park_rounded, label: 'Tree'),
                  _DetectedTag(icon: Icons.local_florist_rounded, label: 'Flower'),
                  _DetectedTag(icon: Icons.eco_rounded, label: 'Apple'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 拍攝新照片按鈕
            ElevatedButton.icon(
              onPressed: _simulateCapture,
              icon: const Icon(Icons.photo_camera_rounded),
              label: const Text('Take Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Vocabulary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),

            // 單字列表與星號收藏按鈕
            ...items.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.cardWhite,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.word,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.meaning,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: item.isStarred ? 'Unstar' : 'Star',
                      icon: Icon(
                        item.isStarred ? Icons.star_rounded : Icons.star_border_rounded,
                        color: item.isStarred ? AppColors.accent : AppColors.textMuted,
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
    );
  }
}

class _DetectedTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetectedTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const Icon(Icons.arrow_downward_rounded, size: 16, color: AppColors.accent),
        CircleAvatar(
          backgroundColor: AppColors.accent.withValues(alpha: 0.18),
          child: Icon(icon, color: AppColors.accent),
        ),
      ],
    );
  }
}