# 설계 27. Play 업로드 도구를 공용으로 (설계 26 개정)

> 근거: 사용자 지시 2026-12-09("공용으로 바꾸기"). 설계 26의 업로드 스크립트를 이 PC의 다른 앱(예: 모아권)에서도 쓰게 한다. 하루칸의 배포 범위(internal만, 설계 21)와 안전장치는 그대로 둔다. 검증: REQ-RL-01~06, TC-RL-01~10. 작성 2026-12-09.

## 1. 구조
| 위치 | 내용 |
|---|---|
| `~/.claude/skills/play-upload/` (전역 스킬, 저장소 밖) | `SKILL.md`(Claude 실행 절차), `scripts/play_upload.py`, `scripts/test_play_upload.py`, `requirements.txt` |
| 각 앱 저장소 루트 `play-upload.json` | 그 앱의 패키지 이름·경로 설정(키는 넣지 않음) |
| 하루칸 | `play-upload.json` 추가, `tool/play_upload.py`·`tool/test_play_upload.py`·`tool/requirements-play.txt`는 삭제(공용으로 옮김) |

- 스크립트는 한 벌만 두고, 고칠 때도 한 곳만 고친다.
- 하루칸 저장소만 받은 PC에는 이 도구가 없다. 업로드는 이 개발 PC에서만 하므로 받아들인다. 도구를 다시 만들어야 하면 설계 26·27로 재현할 수 있다.

## 2. 설정 파일 `play-upload.json`
```json
{
  "package": "app.timetracker.time_tracker",
  "pubspec": "pubspec.yaml",
  "aab": "dist/harukan-{name}+{code}.aab",
  "notes": "docs/store/listing.md",
  "language": "ko-KR",
  "signing_alias": "upload",
  "key_env": "HARUKAN_PLAY_KEY",
  "key": "D:/key/play-publisher.json"
}
```
| 키 | 필수 | 뜻 |
|---|---|---|
| `package` | ✅ | 패키지 이름. AAB 안 매니페스트에 이 이름이 없으면 멈춘다(3절 6) |
| `pubspec` | ✅ | 버전(`version: 이름+코드`)을 읽을 파일, 저장소 기준 경로 |
| `aab` | ✅ | AAB 경로 틀. `{name}`·`{code}`는 pubspec 버전으로 바뀐다 |
| `notes` | ✅ | 출시명·출시 노트 문서(4절 형식) |
| `language` | – | 출시 노트 언어 태그. 기본 `ko-KR` |
| `signing_alias` | – | 업로드 키 별칭. AAB에 `META-INF/<대문자>.RSA`·`.SF`가 있어야 한다. 기본 `upload` |
| `key_env` / `key` | – | 서비스 계정 키 경로를 담은 환경 변수 이름 / 기본 경로. 우선순위는 `--key` → `key_env` → `key` |

- 경로는 모두 저장소 안이어야 한다(`..`로 밖에 나가거나 절대 경로면 멈춤). 예외는 `key`뿐이고, `key`는 반대로 **저장소 밖이어야 한다**. 키를 저장소 안에 두면 멈춘다.
- **트랙은 설정할 수 없다(internal 고정).** 다른 트랙이 필요해지면 그 앱의 설계에서 따로 정한다.
- 알 수 없는 키가 있으면 멈춘다. 오타(`track` 등)를 조용히 무시하지 않기 위해서다.

## 3. 점검 (설계 26 4.2절에서 바뀐 점)
1. 스크립트 위치와 상관없이 `--project <저장소>`(기본: 현재 폴더)의 `play-upload.json`을 읽는다. 파일이 없거나 형식이 틀리면 종료 코드 2.
2. 버전: `pubspec`의 `version: 이름+코드`.
3. AAB: `aab` 틀 경로, 업로드 키 서명(`signing_alias`), 파일 이름에 든 버전 일치(틀에 `{code}`가 있을 때).
4. 출시명·노트: `notes` 문서에서 그 버전 코드 항목(4절)을 찾고, 출시명 50자 이하·노트 1~500자인지 본다.
5. 키: 미리 보기에서는 있는지만 보고, `--upload`일 때 없으면 멈춘다.
6. **(새) 패키지 대조**: AAB의 `base/manifest/AndroidManifest.xml`에 `package` 문자열이 들어 있어야 한다. 설정을 다른 앱에서 복사해 와서 패키지를 잘못 둔 경우를 올리기 전에 막는다. API 요청 경로도 이 `package`를 쓴다.

- 패키지 대조는 보조 점검이다. 매니페스트 어딘가에 같은 문자열 필드가 있으면 통과할 수 있지만, 실제로 올리는 대상은 URL의 `package`이고 Play 서버가 AAB 패키지와 다르면 거부한다.
- `language`는 언어 태그 형식(`ko-KR` 꼴)만 받는다.
- CLI 인자(`--aab`, `--key`)는 사용자가 직접 고른 값이라 저장소 안 제한을 두지 않는다. 서명·패키지·버전 점검은 그대로 적용한다. 설정 파일 값만 저장소 경계 검사를 한다.
- 미리 보기는 키 파일 **이름**(경로 마지막 부분)과 있음/없음을 보여 준다. 설정이 다른 앱의 키를 가리키는지 사용자가 알아볼 수 있게 하려는 것이다. 내용과 전체 경로는 출력하지 않는다.

업로드 흐름(insert → tracks.get → upload → tracks.update → commit, 실패 시 편집 삭제)은 설계 26 4.3절 그대로다.

## 4. 출시 노트 문서 형식 (앱 공통)
````
### <버전 이름> (<버전 코드>) …
- 출시명: `<출시명>`
- 출시 노트:
```
<ko-KR>
…본문…
</ko-KR>
```
````
- 하루칸은 `docs/store/listing.md` 7절이 이미 이 형식이다. 언어 태그는 `language`를 따른다.

## 5. Claude 실행 절차 (`SKILL.md`)
1. 그 저장소에 `play-upload.json`이 없으면 만들기를 제안한다. 패키지 이름은 그 앱의 `applicationId`에서 읽어 사용자에게 확인받는다.
2. 미리 보기(`--project`)를 돌려 버전, 트랙, 상태, 출시명, 노트를 보여 준다.
3. 사용자가 그 업로드를 확인하면 `--upload`를 실행한다. `--rollout`은 사용자가 바로 배포하라고 했을 때만 쓴다. 확인은 업로드마다 새로 받는다.
4. 성공하면 노트 문서의 그 버전 제목 옆에 `— Play 업로드 YYYY-MM-DD (draft|배포)`를 적고, 그 저장소 규칙대로 커밋한다.
5. 키 파일은 열지 않는다. 키는 앱마다 다른 서비스 계정을 권장한다(키 하나가 새면 그 앱만 영향).

## 6. 보안 (설계 26 5절에 더해)
| 항목 | 처리 |
|---|---|
| 잘못된 앱 | 설정 `package`와 AAB 매니페스트 대조(3절 6), 설정 경로가 저장소 밖으로 못 나감 |
| 키 위치 | `key`가 저장소 안이면 멈춤. 각 저장소 `.gitignore`에도 키 패턴을 둔다(하루칸은 설계 26에서 추가함) |
| 설정 파일 | 공개 저장소에 올라가도 되는 값만 둔다(패키지 이름·경로). 키 경로는 PC 경로일 뿐 비밀이 아니다 |

## 7. 하루칸 문서 갱신
- 설계 26 머리에 "도구 위치는 설계 27로 바뀜"을 적는다.
- `02-functional-spec.md` 1.3 RL 행: 코드 경로는 `play-upload.json`과 전역 스킬, 테스트 실행은 `python ~/.claude/skills/play-upload/scripts/test_play_upload.py`.
- `listing.md` 7절 머리말과 `docs/README.md` 인덱스를 고친다.
- REQ-RL-06(설정 파일·패키지 대조), TC-RL-09~10을 추가한다. TC-RL-05는 하루칸 실제 문서로 미리 보기를 돌리는 S 항목으로 바꾼다.

## 8. 완료 기준
| ID | 기준 |
|---|---|
| C1 | 스킬 테스트 통과: TC-RL-01~04·06~07(설계 26)과 TC-RL-09~10(새) |
| C2 | 하루칸 저장소에서 `python ~/.claude/skills/play-upload/scripts/play_upload.py`(미리 보기) 통과, 1.0.0 (4) 출시명·노트가 나옴 — TC-RL-05 (S) |
| C3 | 변경분 보안 검토(`code-reviewer` 병렬): 설정으로 internal 밖이나 저장소 밖으로 갈 수 없는가, 패키지 대조, 키 비출력 |
| C4 | (D) 사용자 설정 뒤 실제 업로드 — TC-RL-08 |
