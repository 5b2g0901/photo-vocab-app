// 單字資料模型（包含英文單字、中文解釋、等級分類與是否加入星號收藏）
class VocabItem {
  final String word; // 英文單字
  final String meaning; // 繁體中文意思
  final String category; // 難度等級（例如：A1、A2、B1）
  bool isStarred; // 是否已按星號收藏

  VocabItem({
    required this.word,
    required this.meaning,
    required this.category,
    this.isStarred = false,
  });
}

// 初始測試用單字清單
final List<VocabItem> initialVocabList = [
  VocabItem(word: 'Apple', meaning: '蘋果', category: 'A1', isStarred: true),
  VocabItem(word: 'Flower', meaning: '花朵', category: 'A1', isStarred: true),
  VocabItem(word: 'Tree', meaning: '樹木', category: 'A1', isStarred: false),
  VocabItem(word: 'Book', meaning: '書本', category: 'A2', isStarred: false),
  VocabItem(word: 'Window', meaning: '窗戶', category: 'B1', isStarred: false),
];