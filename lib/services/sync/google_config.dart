/// 구글 로그인 설정 (설계 20 3.5·5절).
///
/// 구글 클라우드 콘솔에서 만든 **웹** OAuth 클라이언트 ID (`….apps.googleusercontent.com`).
/// 공개 값이라 비밀이 아니다. Android OAuth 클라이언트(패키지 `app.timetracker.time_tracker` + 서명 SHA-1)도
/// 같은 프로젝트에 있어야 로그인이 된다. 비어 있으면 설정에 "동기화 준비 안 됨"을 보여 준다.
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID', defaultValue: '132316714039-1du4rrfrft8q20e5p9ben1fad7nfpqii.apps.googleusercontent.com');

/// 드라이브 앱 전용 폴더만.
const driveScopes = ['https://www.googleapis.com/auth/drive.appdata'];
