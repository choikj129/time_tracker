import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text.dart';
import 'privacy_policy_text.dart';

/// 설정 > 앱 정보 > 개인정보처리방침 (설계 21 4-1절, REQ-ST-05).
/// 본문은 docs/store/privacy-policy.md 에서 생성한 [privacySections] — 웹 공개본과 같다. 인터넷 없이 보인다.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('개인정보처리방침', style: AppText.pageTitle)),
        body: ListView(
          key: const ValueKey('privacy-page'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(privacyTitle, style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(privacyDate, style: AppText.label),
            for (final p in privacyIntro) ...[
              const SizedBox(height: 12),
              Text(p, style: AppText.body.copyWith(height: 1.6)),
            ],
            for (final (title, items) in privacySections) ...[
              const SizedBox(height: 24),
              Text(title, style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.ink)),
              const SizedBox(height: 6),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(right: 8), child: Text('·', style: AppText.body.copyWith(color: AppColors.sub))),
                      Expanded(child: SelectableText(item, style: AppText.body.copyWith(height: 1.6))),
                    ],
                  ),
                ),
            ],
          ],
        ),
      );
}
