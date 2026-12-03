"""개인정보처리방침 한 곳(docs/store/privacy-policy.md)에서 웹 HTML과 앱 본문을 만든다 (설계 21 4-1절).
실행: python -I tool/gen_privacy.py"""
import html, json, pathlib

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / 'docs/store/privacy-policy.md').read_text(encoding='utf-8').splitlines()

title = src[0].lstrip('# ').strip()
date = src[1].strip()
intro, sections, cur = [], [], None
for line in src[2:]:
    line = line.rstrip()
    if not line:
        continue
    if line.startswith('## '):
        cur = {'title': line[3:].strip(), 'items': []}
        sections.append(cur)
    elif line.startswith('- '):
        cur['items'].append(line[2:].strip())
    else:
        (cur['items'] if cur else intro).append(line.strip())

# 웹 HTML
body = [f'<h1>{html.escape(title)}</h1>', f'<p class="date">{html.escape(date)}</p>']
body += [f'<p>{html.escape(p)}</p>' for p in intro]
for s in sections:
    body.append(f'<h2>{html.escape(s["title"])}</h2>')
    body.append('<ul>' + ''.join(f'<li>{html.escape(i)}</li>' for i in s['items']) + '</ul>')
page = f'''<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<!-- 생성 파일: docs/store/privacy-policy.md 를 고친 뒤 tool/gen_privacy.py 실행 -->
<style>
  :root {{ --ink: #1F3A5F; --text: #2B2B2B; --sub: #6B6B6B; --paper: #FBFAF7; --rule: #E4E1DA; }}
  body {{ margin: 0; background: var(--paper); color: var(--text); font: 16px/1.7 system-ui, "Apple SD Gothic Neo", "Malgun Gothic", sans-serif; }}
  main {{ max-width: 680px; margin: 0 auto; padding: 32px 16px 64px; }}
  h1 {{ color: var(--ink); font-size: 24px; margin: 0 0 4px; }}
  h2 {{ color: var(--ink); font-size: 17px; margin: 32px 0 8px; padding-bottom: 4px; border-bottom: 1px solid var(--rule); }}
  .date {{ color: var(--sub); font-size: 14px; }}
  ul {{ padding-left: 20px; }}
  li {{ margin-bottom: 6px; }}
</style>
</head>
<body>
<main>
{chr(10).join(body)}
</main>
</body>
</html>
'''
(root / 'docs/store/privacy-policy.html').write_text(page, encoding='utf-8')

# 앱 본문 (Dart)
def d(s):
    return json.dumps(s, ensure_ascii=False).replace('$', r'\$')
dart = ['// 생성 파일: docs/store/privacy-policy.md 를 고친 뒤 `python -I tool/gen_privacy.py` (설계 21 4-1절).',
        '// ignore_for_file: lines_longer_than_80_chars', '',
        f'const privacyTitle = {d(title)};', f'const privacyDate = {d(date)};',
        'const privacyIntro = <String>[' + ', '.join(d(p) for p in intro) + '];',
        'const privacySections = <(String, List<String>)>[']
for s in sections:
    dart.append(f'  ({d(s["title"])}, [' + ', '.join(d(i) for i in s['items']) + ']),')
dart.append('];')
(root / 'lib/features/settings/privacy_policy_text.dart').write_text('\n'.join(dart) + '\n', encoding='utf-8')
print(len(sections), 'sections')
