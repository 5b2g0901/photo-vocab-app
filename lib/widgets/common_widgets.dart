import 'package:flutter/material.dart';

// 應用程式色彩設定：背景色 #E2D9BC，強調色與按鈕色 #80ABD7
class AppColors {
  static const Color background = Color(0xFFE2D9BC); // 背景色
  static const Color accent = Color(0xFF80ABD7); // 按鈕與細節強調色
  static const Color textDark = Color(0xFF2D3142); // 深色文字
  static const Color textMuted = Color(0xFF7A7F8C); // 次要灰色文字
  static const Color cardWhite = Color(0xFFFCFBF7); // 白色圓角卡片底色
}

// 應用程式品牌標誌元件
class AppBrandLogo extends StatelessWidget {
  final double size; // 標誌方塊大小
  final bool showTitle; // 是否顯示標題與副標題

  const AppBrandLogo({
    super.key,
    this.size = 64,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.pets_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: 12),
          Text(
            'Photo Vocab',
            style: TextStyle(
              fontSize: size > 70 ? 26 : 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '透過照片學習英文單字',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

// 圓角白底輸入框元件（用於登入與註冊畫面）
class CustomAuthField extends StatelessWidget {
  final String label; // 欄位標籤
  final String? hintText; // 提示文字
  final IconData icon; // 左側圖示
  final TextEditingController controller; // 輸入控制器
  final bool obscureText; // 是否隱藏密碼
  final TextInputType? keyboardType; // 鍵盤類型
  final Widget? suffixIcon; // 右側附加按鈕（例如顯示/隱藏密碼）

  const CustomAuthField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.accent, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextField(
                  controller: controller,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: AppColors.textMuted.withValues(alpha: 0.6),
                      fontWeight: FontWeight.normal,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.only(top: 4, bottom: 2),
                    border: InputBorder.none,
                  ),
                ),
              ],
            ),
          ),
          if (suffixIcon != null) suffixIcon!,
        ],
      ),
    );
  }
}

// 畫面底部四隻寵物腳掌裝飾元件
class BottomPawsDecoration extends StatelessWidget {
  const BottomPawsDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        height: 95,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildPaw(
              height: 85,
              color: const Color(0xFFD67A45),
              padColor: const Color(0xFFF3B58E),
            ),
            _buildPaw(
              height: 92,
              color: const Color(0xFFB39B93),
              padColor: const Color(0xFFE7C5BE),
            ),
            _buildPaw(
              height: 68,
              color: const Color(0xFFE69A6C),
              padColor: const Color(0xFFF8D0B5),
            ),
            _buildPaw(
              height: 88,
              color: const Color(0xFF9C8489),
              padColor: const Color(0xFFF2C8C8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaw({
    required double height,
    required Color color,
    required Color padColor,
  }) {
    return Container(
      width: 54,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                3,
                (_) => Container(
                  width: 10,
                  height: 12,
                  decoration: BoxDecoration(
                    color: padColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: 24,
              height: 16,
              decoration: BoxDecoration(
                color: padColor,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}