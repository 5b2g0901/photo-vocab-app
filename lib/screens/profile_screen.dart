import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/saved_words_screen.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';

// 個人資訊畫面：提供 Photo、Voca 收藏單字與帳號資訊
class ProfileScreen extends StatelessWidget {
  final String userEmail;
  final List<VocabItem> vocabList;
  final VoidCallback onOpenCameraTab;
  final VoidCallback onDataChanged;

  const ProfileScreen({
    super.key,
    required this.userEmail,
    required this.vocabList,
    required this.onOpenCameraTab,
    required this.onDataChanged,
  });

  @override
  Widget build(BuildContext context) {
    final starredCount = vocabList.where((e) => e.isStarred).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Profile',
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
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            _ProfilePillButton(
              title: 'Photo',
              subtitle: '前往拍照與辨識單字',
              onTap: onOpenCameraTab,
            ),
            const SizedBox(height: 16),
            _ProfilePillButton(
              title: 'Voca',
              subtitle: '已收藏 $starredCount 個單字',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SavedWordsScreen(vocabList: vocabList),
                  ),
                );
                onDataChanged();
              },
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Personal Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '登入帳號：$userEmail',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFD46A4E)),
              label: const Text(
                'Logout',
                style: TextStyle(
                  color: Color(0xFFD46A4E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilePillButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfilePillButton({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.cardWhite,
          foregroundColor: AppColors.textDark,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppColors.accent, width: 1.5),
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}