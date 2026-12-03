/// 카테고리 아이콘 추천 사전과 묶음별 아이콘판 (F-T06). 인터넷 없이 앱 안에서 동작.
///
/// 설계: docs/design/04-m1-weekly.md 5.9절.
library;

import 'blocks/block_info.dart';

/// 묶음별 아이콘판: 5묶음 × 14개.
const iconGroups = <String, List<String>>{
  '공부·일': ['📝', '🔤', '🎧', '📚', '✏️', '💻', '📊', '🧮', '🗂️', '🎓', '📐', '🧪', '📎', '💼'],
  '몸·건강': ['🏋️', '💪', '🏃', '🥗', '🧘', '🚴', '🏊', '⚽', '🏸', '🥾', '💊', '🛌', '🚶', '🍎'],
  '생활': ['🍚', '🚌', '🧹', '🛒', '🍳', '🚿', '🧺', '🏠', '💰', '📦', '🐶', '👶', '🚗', '☕'],
  '취미': ['🎨', '🎸', '🎹', '📷', '🎮', '🧩', '🪴', '🧶', '✍️', '🎬', '🎤', '♟️', '🎲', '🍰'],
  '폰·쉼': ['📱', '▶️', '💬', '🛋️', '😴', '🍿', '📺', '🎵', '🌙', '😶', '🛍️', '🗞️', '🍺', '🌿'],
};

/// 이름 낱말 → 추천 4개. 이름에 낱말이 들어 있으면 일치(먼저 적힌 낱말 우선).
const iconDictionary = <String, List<String>>{
  '토익': ['📝', '🔤', '🎧', '📚'],
  '영어': ['🔤', '🗣️', '🎧', '📚'],
  '단어': ['🔤', '📝', '📚', '✏️'],
  '공부': ['📚', '✏️', '📝', '🎓'],
  '수업': ['🎓', '📚', '🏫', '✏️'],
  '강의': ['🎓', '💻', '🎧', '📝'],
  '시험': ['📝', '✏️', '📚', '⏰'],
  '자소서': ['📝', '✍️', '💼', '📎'],
  '코딩': ['💻', '⌨️', '🧑‍💻', '🧪'],
  '개발': ['💻', '⌨️', '🧪', '🛠️'],
  '업무': ['💼', '💻', '📊', '🗂️'],
  '회의': ['🗣️', '💼', '📊', '☕'],
  '과제': ['📝', '📎', '💻', '📚'],
  '팀플': ['👥', '💻', '📊', '🗣️'],
  '독서': ['📖', '📚', '☕', '🔖'],
  '책': ['📖', '📚', '🔖', '☕'],
  '글쓰기': ['✍️', '📝', '🖋️', '📓'],
  '운동': ['💪', '🏃', '🏋️', '🧘'],
  '헬스': ['🏋️', '💪', '🏃', '🥗'],
  '요가': ['🧘', '🌿', '💪', '🫁'],
  '러닝': ['🏃', '👟', '⏱️', '🌳'],
  '산책': ['🚶', '🌳', '🐶', '🌤️'],
  '수면': ['😴', '🛌', '🌙', '💤'],
  '잠': ['😴', '🛌', '🌙', '💤'],
  '식사': ['🍚', '🍳', '🥗', '🍜'],
  '밥': ['🍚', '🍜', '🍳', '🥢'],
  '이동': ['🚌', '🚇', '🚗', '🚶'],
  '출근': ['🚇', '🚌', '💼', '🚗'],
  '휴식': ['🛋️', '☕', '🌿', '😌'],
  '청소': ['🧹', '🧺', '🧽', '🏠'],
  '집안일': ['🧹', '🧺', '🍳', '🏠'],
  '장보기': ['🛒', '🥬', '💰', '🛍️'],
  'sns': ['📱', '💬', '📸', '👍'],
  '인스타': ['📸', '📱', '💬', '👍'],
  '유튜브': ['▶️', '📺', '📱', '🍿'],
  '넷플': ['🍿', '📺', '🎬', '🛋️'],
  '게임': ['🎮', '🕹️', '👾', '🎲'],
  '웹툰': ['📱', '💬', '📖', '😶'],
  '멍': ['😶', '🛋️', '☁️', '📱'],
  '쇼핑': ['🛍️', '🛒', '💳', '📱'],
  '음악': ['🎵', '🎧', '🎸', '🎹'],
  '그림': ['🎨', '✏️', '🖌️', '📓'],
  '술': ['🍺', '🍷', '🍶', '👥'],
  '약속': ['👥', '☕', '🍽️', '🗓️'],
};

/// 종류별 기본 묶음 (사전에 없을 때 앞 4개를 추천).
String defaultGroupFor(CategoryType type) => switch (type) {
      CategoryType.focus => '공부·일',
      CategoryType.waste => '폰·쉼',
      CategoryType.neutral => '생활',
    };

/// 이름에 어울리는 아이콘 4개.
List<String> suggestIcons(String name, CategoryType type) {
  final key = name.trim().toLowerCase();
  if (key.isNotEmpty) {
    for (final e in iconDictionary.entries) {
      if (key.contains(e.key)) return e.value;
    }
  }
  return iconGroups[defaultGroupFor(type)]!.take(4).toList();
}

/// 아이콘이 없을 때 보여 줄 첫 글자.
String initialOf(String name) {
  final t = name.trim();
  if (t.isEmpty) return '?';
  return String.fromCharCode(t.runes.first).toUpperCase();
}

/// 종류별 색 6개 (ARGB). 디자인 가이드 2절 + 04-m1-weekly 5.9절.
const categoryPalettes = <CategoryType, List<int>>{
  CategoryType.focus: [0xFF1F3A5F, 0xFF2F6FD1, 0xFF4A9BE0, 0xFF2C8C99, 0xFF5560C9, 0xFF7C9CC4],
  CategoryType.waste: [0xFFC8102E, 0xFFE0446A, 0xFFF07C9B, 0xFFB5476B, 0xFFE8743B, 0xFFD64545],
  CategoryType.neutral: [0xFFA9ADA6, 0xFF7D8A80, 0xFF5E8C6A, 0xFF8FB59A, 0xFFB0A48A, 0xFF6F7C8C],
};

/// 첫 실행 추천 카테고리 (S-00).
class CategorySeed {
  const CategorySeed(this.name, this.type, this.icon);

  final String name;
  final CategoryType type;
  final String icon;
}

const onboardingSeeds = <CategorySeed>[
  CategorySeed('공부', CategoryType.focus, '📚'),
  CategorySeed('업무', CategoryType.focus, '💼'),
  CategorySeed('독서', CategoryType.focus, '📖'),
  CategorySeed('운동', CategoryType.focus, '💪'),
  CategorySeed('SNS', CategoryType.waste, '📱'),
  CategorySeed('유튜브', CategoryType.waste, '▶️'),
  CategorySeed('멍때림', CategoryType.waste, '😶'),
  CategorySeed('수면', CategoryType.neutral, '😴'),
  CategorySeed('식사', CategoryType.neutral, '🍚'),
  CategorySeed('이동', CategoryType.neutral, '🚌'),
  CategorySeed('휴식', CategoryType.neutral, '🛋️'),
];
