"""tool/play_upload.py 테스트 (설계 26, TC-RL-01~07). 네트워크 없이 실행한다.

실행: python -m unittest tool/test_play_upload.py
"""

import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import play_upload as pu  # noqa: E402

LISTING = """# 문서
## 7. 버전별 출시명·출시 노트
### 1.0.0 (3) — 2026-12-03
- 출시명: `1.0.0 (3) 이전`
- 출시 노트:
```
<ko-KR>
- 이전 노트
</ko-KR>
```

### 1.0.0 (4) — 2026-12-04
- 출시명: `{name}`
- 출시 노트:
```
<ko-KR>
{notes}
</ko-KR>
```
"""


def make_root(tmp: Path, *, version="1.0.0+4", name="1.0.0 (4) 테스트", notes="- 새 기능", signed=True, aab_name=None):
    (tmp / "pubspec.yaml").write_text(f"name: x\nversion: {version}\n", encoding="utf-8")
    (tmp / "docs" / "store").mkdir(parents=True)
    (tmp / "docs" / "store" / "listing.md").write_text(LISTING.format(name=name, notes=notes), encoding="utf-8")
    (tmp / "dist").mkdir()
    aab = tmp / "dist" / (aab_name or f"harukan-{version}.aab")
    with zipfile.ZipFile(aab, "w") as z:
        z.writestr("base/manifest/AndroidManifest.xml", b"x")
        if signed:
            z.writestr("META-INF/UPLOAD.SF", b"sf")
            z.writestr("META-INF/UPLOAD.RSA", b"rsa")
    return aab


class FakeResp:
    def __init__(self, status=200, body=None):
        self.status_code = status
        self._body = body if body is not None else {}
        self.content = json.dumps(self._body).encode()

    def json(self):
        return self._body


class FakeSession:
    def __init__(self, track_codes=(), fail=None, bundle_code=4, track_404=False, sha=None, interrupt=None):
        self.calls = []
        self.track_codes = list(track_codes)
        self.fail = fail
        self.bundle_code = bundle_code
        self.track_404 = track_404
        self.sha = sha
        self.interrupt = interrupt

    def _r(self, step, ok_body):
        if self.fail == step:
            return FakeResp(500, {"error": {"message": "server error"}})
        return FakeResp(200, ok_body)

    def post(self, url, **kw):
        if url.endswith("/edits"):
            self.calls.append(("insert", url))
            return self._r("insert", {"id": "E1"})
        if url.endswith(":commit"):
            self.calls.append(("commit", url))
            return self._r("commit", {"id": "E1"})
        if "/upload/" in url:
            assert isinstance(kw["data"], bytes)  # 재전송해도 같은 본문
            self.calls.append(("upload", url, kw.get("params"), kw.get("headers")))
            if self.interrupt == "upload":
                raise KeyboardInterrupt
            body = {"versionCode": self.bundle_code}
            if self.sha:
                body["sha256"] = self.sha
            return self._r("upload", body)
        raise AssertionError(url)

    def get(self, url, **kw):
        self.calls.append(("get_track", url))
        if self.track_404:
            return FakeResp(404, {"error": {"message": "not found"}})
        rel = [{"versionCodes": [str(c) for c in self.track_codes], "status": "completed"}] if self.track_codes else []
        return self._r("get_track", {"track": "internal", "releases": rel})

    def put(self, url, json=None, **kw):
        self.calls.append(("update", url, json))
        return self._r("update", json)

    def delete(self, url, **kw):
        self.calls.append(("delete", url))
        return FakeResp(204, {})


class Base(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.tmp = Path(self._tmp.name)
        self.out = []

    def tearDown(self):
        self._tmp.cleanup()

    def run_main(self, argv, session=None, key=True):
        keyfile = self.tmp / "key.json"
        if key:
            keyfile.write_text('{"type": "fake"}', encoding="utf-8")
        argv = argv + ["--key", str(keyfile)]
        factory = (lambda k: session) if session is not None else (lambda k: self.fail("네트워크를 쓰면 안 됨"))
        return pu.main(argv, root=self.tmp, session_factory=factory, log=self.out.append)


class TrackTest(Base):
    def test_track_fixed_internal(self):
        """TC-RL-01: 트랙 옵션 없음, 요청 경로는 항상 internal"""
        make_root(self.tmp)
        with self.assertRaises(SystemExit):
            self.run_main(["--track", "production"])
        s = FakeSession(track_codes=[3])
        self.assertEqual(self.run_main(["--upload"], session=s), 0)
        track_urls = [c[1] for c in s.calls if c[0] in ("get_track", "update")]
        self.assertTrue(track_urls and all(u.endswith("/tracks/internal") for u in track_urls))
        self.assertEqual(s.calls[-2][2]["track"], "internal")


class CheckTest(Base):
    def test_version_mismatch(self):
        """TC-RL-02: AAB 이름 버전이 pubspec과 다르면 멈춤"""
        aab = make_root(self.tmp, aab_name="harukan-1.0.0+3.aab")
        self.assertEqual(self.run_main(["--aab", str(aab)]), 2)
        self.assertIn("pubspec", self.out[-1])

    def test_unsigned_or_missing(self):
        """TC-RL-03: 업로드 키 서명 없음 / 파일 없음"""
        make_root(self.tmp, signed=False)
        self.assertEqual(self.run_main([]), 2)
        self.assertIn("업로드 키", self.out[-1])
        self.assertEqual(self.run_main(["--aab", str(self.tmp / "none.aab")]), 2)

    def test_notes(self):
        """TC-RL-04: 항목 없음 / 노트 501자 / 빈 노트 / 출시명 51자"""
        cases = [
            dict(version="1.0.0+5"),
            dict(notes="가" * 501),
            dict(notes=""),
            dict(name="가" * 51),
        ]
        for kw in cases:
            with self.subTest(kw=list(kw)):
                with tempfile.TemporaryDirectory() as d:
                    root = Path(d)
                    make_root(root, **kw)
                    out = []
                    code = pu.main([], root=root, session_factory=lambda k: self.fail("네트워크"), log=out.append)
                    self.assertEqual(code, 2, out)

    def test_real_listing(self):
        """TC-RL-05: 실제 listing.md·pubspec에서 현재 버전 항목을 읽는다"""
        name, code = pu.read_version(pu.ROOT / "pubspec.yaml")
        title, notes = pu.read_release_notes(pu.ROOT / "docs" / "store" / "listing.md", code)
        self.assertTrue(title.startswith(f"{name} ({code})"))
        self.assertTrue(0 < len(notes) <= pu.MAX_NOTES)
        self.assertNotIn("<ko-KR>", notes)


class PreviewTest(Base):
    def test_preview_no_network_and_upload_needs_key(self):
        """TC-RL-06: 기본은 미리 보기(네트워크 0), 키 없으면 --upload 멈춤"""
        make_root(self.tmp)
        self.assertEqual(self.run_main([], key=False), 0)
        text = "\n".join(self.out)
        self.assertIn("internal", text)
        self.assertIn("draft", text)
        self.assertIn("키 파일: 없음", text)
        self.out.clear()
        self.assertEqual(self.run_main(["--upload"], key=False), 2)


class UploadFlowTest(Base):
    def test_success_order_and_body(self):
        """TC-RL-07: 정상 순서와 출시 본문"""
        make_root(self.tmp)
        s = FakeSession(track_codes=[3])
        self.assertEqual(self.run_main(["--upload"], session=s), 0)
        self.assertEqual([c[0] for c in s.calls], ["insert", "get_track", "upload", "update", "commit"])
        up = s.calls[2]
        self.assertEqual(up[2], {"uploadType": "media"})
        self.assertTrue(up[1].startswith("https://androidpublisher.googleapis.com/upload/"))
        rel = s.calls[3][2]["releases"][0]
        self.assertEqual(rel["status"], "draft")
        self.assertEqual(rel["versionCodes"], ["4"])
        self.assertEqual(rel["releaseNotes"], [{"language": "ko-KR", "text": "- 새 기능"}])
        self.assertEqual(rel["name"], "1.0.0 (4) 테스트")

    def test_rollout(self):
        make_root(self.tmp)
        s = FakeSession()
        self.assertEqual(self.run_main(["--upload", "--rollout"], session=s), 0)
        self.assertEqual(s.calls[3][2]["releases"][0]["status"], "completed")

    def test_existing_code_stops_before_upload(self):
        """TC-RL-07: 트랙에 같은 코드 → 업로드 전 멈추고 편집 삭제"""
        make_root(self.tmp)
        s = FakeSession(track_codes=[4])
        self.assertEqual(self.run_main(["--upload"], session=s), 1)
        self.assertEqual([c[0] for c in s.calls], ["insert", "get_track", "delete"])

    def test_failures_delete_edit(self):
        """TC-RL-07: 업로드·트랙 갱신·확정 실패 → 편집 삭제, 비밀 값 출력 없음"""
        for step in ("upload", "update", "commit"):
            with self.subTest(step=step):
                self.out.clear()
                with tempfile.TemporaryDirectory() as d:
                    root = Path(d)
                    make_root(root)
                    key = root / "key.json"
                    key.write_text('{"private_key": "SECRET-VALUE"}', encoding="utf-8")
                    s = FakeSession(fail=step)
                    code = pu.main(["--upload", "--key", str(key)], root=root, session_factory=lambda k: s, log=self.out.append)
                    self.assertEqual(code, 1)
                    self.assertEqual(s.calls[-1][0], "delete")
                    self.assertNotIn("commit", [c[0] for c in s.calls if step != "commit"])
                    text = "\n".join(self.out)
                    self.assertNotIn("SECRET-VALUE", text)
                    self.assertIn("HTTP 500", text)

    def test_empty_track_404(self):
        """TC-RL-07 보강: 트랙 읽기 404(첫 업로드)는 빈 트랙으로 보고 계속"""
        make_root(self.tmp)
        s = FakeSession(track_404=True)
        self.assertEqual(self.run_main(["--upload"], session=s), 0)
        self.assertEqual(s.calls[-1][0], "commit")

    def test_sha_mismatch_and_interrupt_delete_edit(self):
        """TC-RL-07 보강: 올라간 sha256이 다름 / Ctrl+C → 편집 삭제"""
        make_root(self.tmp)
        s = FakeSession(sha="00" * 32)
        self.assertEqual(self.run_main(["--upload"], session=s), 1)
        self.assertEqual(s.calls[-1][0], "delete")
        s2 = FakeSession(interrupt="upload")
        with self.assertRaises(KeyboardInterrupt):
            self.run_main(["--upload"], session=s2)
        self.assertEqual(s2.calls[-1][0], "delete")

    def test_unexpected_error_prints_type_only(self):
        make_root(self.tmp)

        def boom(k):
            raise OSError(f"cannot read {k} token=ya29.…")

        keyfile = self.tmp / "key.json"
        keyfile.write_text("{}", encoding="utf-8")
        code = pu.main(["--upload", "--key", str(keyfile)], root=self.tmp, session_factory=boom, log=self.out.append)
        self.assertEqual(code, 1)
        self.assertEqual(self.out[-1], "업로드 실패: OSError")


if __name__ == "__main__":
    unittest.main()
