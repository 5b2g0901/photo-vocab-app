import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/screens/saved_words_screen.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';

// 首頁畫面：顯示學習等級卡片（A1、A2、B1、B2）與右上角星號收藏入口
class HomeScreen extends StatelessWidget {
  final List<VocabItem> vocabList;
  final VoidCallback onOpenCameraTab;
  final VoidCallback onDataChanged;

  const HomeScreen({
    super.key,
    required this.vocabList,
    required this.onOpenCameraTab,
    required this.onDataChanged,
  });

  @override
  Widget build(BuildContext context) {
    final levels = ['A1', 'A2', 'B1', 'B2'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Home',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // 右上角星號按鈕：開啟已收藏單字清單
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
                  builder: (_) => SavedWordsScreen(vocabList: vocabList),
                ),
              );
              onDataChanged();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '選擇單字學習等級',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                itemCount: levels.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (context, index) {
                  final level = levels[index];
                  return InkWell(
                    onTap: onOpenCameraTab,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: AppColors.accent,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            level,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}