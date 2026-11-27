import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';

// 單字收藏區畫面：顯示所有已按星號儲存的單字
class SavedWordsScreen extends StatefulWidget {
  final List<VocabItem> vocabList;

  const SavedWordsScreen({super.key, required this.vocabList});

  @override
  State<SavedWordsScreen> createState() => _SavedWordsScreenState();
}

class _SavedWordsScreenState extends State<SavedWordsScreen> {
  @override
  Widget build(BuildContext context) {
    final saved = widget.vocabList.where((e) => e.isStarred).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Saved Words',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: saved.isEmpty
          ? const Center(
              child: Text(
                '目前尚未收藏任何單字。\n點擊星號圖示即可儲存單字！',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: saved.length,
              itemBuilder: (context, index) {
                final item = saved[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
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
                        tooltip: 'Unstar',
                        icon: const Icon(Icons.star_rounded, color: AppColors.accent),
                        onPressed: () {
                          setState(() => item.isStarred = false);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}