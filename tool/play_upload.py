"""Play Console 내부 테스트 업로드 (설계 26).

사용:
  python tool/play_upload.py                    # 미리 보기만 (네트워크·키 열기 없음)
  python tool/play_upload.py --upload           # internal 트랙에 draft 출시로 올리기
  python tool/play_upload.py --upload --rollout # 올리고 내부 테스터에게 바로 배포

트랙은 internal로 고정이다(설계 21 범위). 키 내용·토큰은 출력하지 않는다.
종료 코드: 0 성공, 1 업로드 실패, 2 올리기 전 점검 실패.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import sys
import zipfile
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGE = "app.timetracker.time_tracker"
TRACK = "internal"
API = "https://androidpublisher.googleapis.com"
SCOPE = "https://www.googleapis.com/auth/androidpublisher"
DEFAULT_KEY = "D:/key/play-publisher.json"
KEY_ENV = "HARUKAN_PLAY_KEY"
SIGNATURE_FILES = ("META-INF/UPLOAD.RSA", "META-INF/UPLOAD.SF")  # 업로드 키 별칭 upload (설계 21 2절)
MAX_NOTES = 500
MAX_NAME = 50
UPLOAD_TIMEOUT = 300
TIMEOUT = 60


class CheckError(Exception):
    """올리기 전 점검 실패 (종료 코드 2)."""


class UploadError(Exception):
    """업로드 중 실패 (종료 코드 1)."""


@dataclass
class Release:
    version_name: str
    version_code: int
    aab: Path
    name: str
    notes: str


# ---------- 입력 읽기 ----------

def read_version(pubspec: Path) -> tuple[str, int]:
    m = re.search(r"^version:\s*([0-9A-Za-z.\-]+)\+(\d+)\s*$", pubspec.read_text(encoding="utf-8"), re.M)
    if not m:
        raise CheckError("pubspec.yaml에서 version: <이름>+<코드>를 찾지 못했어요")
    return m.group(1), int(m.group(2))


def read_release_notes(listing: Path, version_code: int) -> tuple[str, str]:
    """listing.md 7절에서 그 버전 코드 항목의 (출시명, ko-KR 노트)."""
    text = listing.read_text(encoding="utf-8").replace("\r\n", "\n")
    heads = list(re.finditer(r"^### \S+ \((\d+)\).*$", text, re.M))
    for i, h in enumerate(heads):
        if int(h.group(1)) != version_code:
            continue
        end = heads[i + 1].start() if i + 1 < len(heads) else len(text)
        nxt = re.search(r"^## ", text[h.end():end], re.M)
        section = text[h.end(): h.end() + nxt.start()] if nxt else text[h.end():end]
        name = re.search(r"^- 출시명:\s*`([^`]*)`", section, re.M)
        notes = re.search(r"<ko-KR>\n(.*?)\n?</ko-KR>", section, re.S)
        if not name or not notes:
            raise CheckError(f"listing.md 7절 ({version_code}) 항목에 출시명 또는 <ko-KR> 노트가 없어요")
        return name.group(1).strip(), notes.group(1).strip()
    raise CheckError(f"listing.md 7절에 버전 코드 {version_code} 항목이 없어요")


def check_aab(aab: Path, version_name: str, version_code: int) -> None:
    if not aab.is_file():
        raise CheckError(f"AAB 파일이 없어요: {aab}")
    m = re.fullmatch(r"harukan-(.+)\+(\d+)\.aab", aab.name)
    if m and (m.group(1), int(m.group(2))) != (version_name, version_code):
        raise CheckError(f"AAB 이름의 버전({m.group(1)}+{m.group(2)})이 pubspec({version_name}+{version_code})과 달라요")
    try:
        with zipfile.ZipFile(aab) as z:
            names = set(z.namelist())
    except zipfile.BadZipFile as e:
        raise CheckError("AAB 파일을 열 수 없어요") from e
    if not all(s in names for s in SIGNATURE_FILES):
        raise CheckError("업로드 키로 서명된 AAB가 아니에요 (META-INF/UPLOAD.RSA 없음)")


def check_notes(name: str, notes: str) -> None:
    if not name or len(name) > MAX_NAME:
        raise CheckError(f"출시명은 1~{MAX_NAME}자여야 해요 (지금 {len(name)}자)")
    if not notes or len(notes) > MAX_NOTES:
        raise CheckError(f"출시 노트는 1~{MAX_NOTES}자여야 해요 (지금 {len(notes)}자)")


def prepare(root: Path, aab: Path | None) -> Release:
    version_name, version_code = read_version(root / "pubspec.yaml")
    aab = aab or root / "dist" / f"harukan-{version_name}+{version_code}.aab"
    check_aab(aab, version_name, version_code)
    name, notes = read_release_notes(root / "docs" / "store" / "listing.md", version_code)
    check_notes(name, notes)
    return Release(version_name, version_code, aab, name, notes)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def summary(r: Release, status: str) -> str:
    size = r.aab.stat().st_size / (1024 * 1024)
    return "\n".join([
        f"패키지     {PACKAGE}",
        f"버전       {r.version_name} ({r.version_code})",
        f"트랙       {TRACK}  상태 {status}",
        f"출시명     {r.name}",
        f"AAB        {r.aab.name}  {size:.1f}MB  sha256 {sha256(r.aab)[:16]}…",
        f"출시 노트  {len(r.notes)}자",
        r.notes,
    ])


# ---------- 업로드 ----------

def _edits(edit_id: str = "") -> str:
    base = f"{API}/androidpublisher/v3/applications/{PACKAGE}/edits"
    return f"{base}/{edit_id}" if edit_id else base


def _ok(resp, what: str):
    if resp.status_code // 100 != 2:
        try:
            msg = resp.json().get("error", {}).get("message", "")
        except ValueError:
            msg = ""
        raise UploadError(f"{what} 실패: HTTP {resp.status_code} {msg}".rstrip())
    return resp.json() if resp.content else {}


def upload(session, r: Release, status: str, log=print) -> None:
    """session: requests.Session 호환(AuthorizedSession). 실패하면 편집을 버린다."""
    edit = _ok(session.post(_edits(), json={}, timeout=TIMEOUT), "편집 만들기")
    edit_id = edit["id"]
    try:
        resp = session.get(f"{_edits(edit_id)}/tracks/{TRACK}", timeout=TIMEOUT)
        # 트랙에 출시가 아직 없으면 404일 수 있다 [추정] — 빈 트랙으로 본다
        track = {} if resp.status_code == 404 else _ok(resp, "트랙 읽기")
        codes = [int(c) for rel in track.get("releases", []) for c in rel.get("versionCodes", [])]
        if codes and max(codes) >= r.version_code:
            raise UploadError(f"{TRACK} 트랙에 이미 버전 코드 {max(codes)}이 있어요. pubspec의 +{r.version_code}를 올려 주세요")
        log(f"AAB 올리는 중 ({r.aab.stat().st_size / (1024 * 1024):.1f}MB)…")
        # 바이트로 넘긴다: 토큰 만료로 세션이 다시 보내도 같은 본문이 가게 (파일 객체는 끝 위치에서 빈 본문)
        data = r.aab.read_bytes()
        bundle = _ok(session.post(
            f"{API}/upload/androidpublisher/v3/applications/{PACKAGE}/edits/{edit_id}/bundles",
            params={"uploadType": "media"},
            headers={"Content-Type": "application/octet-stream"},
            data=data,
            timeout=UPLOAD_TIMEOUT,
        ), "AAB 업로드")
        if int(bundle.get("versionCode", -1)) != r.version_code:
            raise UploadError(f"올라간 AAB의 버전 코드({bundle.get('versionCode')})가 {r.version_code}와 달라요")
        if bundle.get("sha256") and bundle["sha256"].lower() != hashlib.sha256(data).hexdigest():
            raise UploadError("올라간 AAB의 sha256이 로컬 파일과 달라요")
        body = {
            "track": TRACK,
            "releases": [{
                "name": r.name,
                "versionCodes": [str(r.version_code)],
                "releaseNotes": [{"language": "ko-KR", "text": r.notes}],
                "status": status,
            }],
        }
        _ok(session.put(f"{_edits(edit_id)}/tracks/{TRACK}", json=body, timeout=TIMEOUT), "트랙 갱신")
        _ok(session.post(f"{_edits(edit_id)}:commit", timeout=TIMEOUT), "편집 확정")
    except BaseException:  # Ctrl+C로 멈춰도 편집을 버린다
        try:
            session.delete(_edits(edit_id), timeout=TIMEOUT)
        except Exception:  # 버리기 실패는 원래 오류를 가리지 않게
            pass
        raise


def make_session(key: Path):
    from google.auth.transport.requests import AuthorizedSession
    from google.oauth2 import service_account

    creds = service_account.Credentials.from_service_account_file(str(key), scopes=[SCOPE])
    return AuthorizedSession(creds)


# ---------- 실행 ----------

def main(argv: list[str] | None = None, root: Path = ROOT, session_factory=make_session, log=print) -> int:
    p = argparse.ArgumentParser(description="하루칸 AAB를 Play Console 내부 테스트 트랙에 올린다 (설계 26)")
    p.add_argument("--upload", action="store_true", help="실제로 올린다 (없으면 미리 보기만)")
    p.add_argument("--rollout", action="store_true", help="draft 대신 바로 내부 테스터에게 배포")
    p.add_argument("--aab", type=Path, help="AAB 경로 (기본 dist/harukan-<버전>.aab)")
    p.add_argument("--key", type=Path, help=f"서비스 계정 키 경로 (기본 ${KEY_ENV} 또는 {DEFAULT_KEY})")
    args = p.parse_args(argv)
    status = "completed" if args.rollout else "draft"
    key = args.key or Path(os.environ.get(KEY_ENV) or DEFAULT_KEY)
    try:
        r = prepare(root, args.aab)
        log(summary(r, status))
        if not args.upload:
            log(f"\n미리 보기만 했어요. 키 파일: {'있음' if key.is_file() else '없음'}. 올리려면 --upload")
            return 0
        if not key.is_file():
            raise CheckError(f"서비스 계정 키 파일이 없어요 ({KEY_ENV} 또는 --key, 설계 26 3절)")
    except CheckError as e:
        log(f"점검 실패: {e}")
        return 2
    try:
        upload(session_factory(key), r, status, log=log)
    except UploadError as e:
        log(f"업로드 실패: {e}")
        return 1
    except Exception as e:  # 네트워크·인증 오류: 종류만 (내용에 경로·토큰이 섞일 수 있음)
        log(f"업로드 실패: {type(e).__name__}")
        return 1
    log(f"\n완료: {r.version_name} ({r.version_code}) → {TRACK} 트랙 {status}. Play Console > 테스트 > 내부 테스트에서 확인하세요")
    return 0


if __name__ == "__main__":
    # Windows 콘솔(cp949)에 없는 문자가 노트에 있어도 멈추지 않게
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    sys.exit(main())
