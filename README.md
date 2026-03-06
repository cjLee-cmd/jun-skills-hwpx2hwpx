# MD2HWPX - Markdown to HWPX 변환 MCP 서버

> **작성자**: 이창준 / (주)파워솔루션
> **라이선스**: [MIT License](./LICENSE)

---

## 개요

Markdown 파일을 **HWPX (한컴 한글 오픈XML)** 형식으로 변환하는 MCP 서버입니다.
Claude Code, Claude Desktop, Gemini CLI, Cursor 등 **모든 MCP 지원 AI 도구**에서 사용할 수 있습니다.

변환된 .hwpx 파일은 한컴 한글에서 바로 열립니다.

### 지원 요소

| 요소 | Markdown 문법 | HWPX 렌더링 |
|------|--------------|-------------|
| 제목 | `# H1` ~ `#### H4` | 자동 번호 부여, 스타일 적용 |
| 표 | `\| 열 \| 열 \|` | 네이티브 `hp:tbl` (헤더 행 강조) |
| 코드 블록 | ` ```code``` ` | 1x1 표, 9pt 고정폭 |
| 글머리 기호 | `- 항목` | 유니코드 bullet, 내어쓰기 |
| 번호 목록 | `1. 항목` | 순차 번호 |
| 인용문 | `> 텍스트` | 이탤릭 10.5pt |
| 굵게 | `**텍스트**` | `<hh:bold/>` |
| 인라인 코드 | `` `코드` `` | 문맥 스타일 상속 |

### 자동 생성 기능

- **표지**: 제목 + 작성자 + 작성일
- **머릿글**: 문서 제목 (매 페이지, 우측 정렬)
- **바닥글**: 페이지 번호 `- N -` (매 페이지, 중앙 정렬)
- **제목 자동 번호**: H2→`1.`, H3→`1.1`, H4→`1.1.1`
- **H2 페이지 나눔**: H2 제목마다 새 페이지 시작

---

## 설치 (macOS / Linux)

아래 한 줄을 터미널에서 실행하면 **모든 설정이 자동으로 완료**됩니다:

```bash
curl -LsSf https://raw.githubusercontent.com/cjLee-cmd/jun-skills-hwpx2hwpx/main/install.sh | sh
```

설치 스크립트가 자동으로 처리하는 것:
1. `uv` 설치 (없을 경우)
2. 소스 코드 다운로드 (`~/jun-skills-hwpx2hwpx`)
3. 의존성 설치
4. **Claude Code MCP 자동 등록** (`~/.claude.json`)
5. **Claude Desktop MCP 자동 등록** (설치된 경우)
6. **Gemini CLI MCP 자동 등록** (`~/.gemini/settings.json`, 설치된 경우)

설치 완료 후 Claude Code / Claude Desktop / Gemini를 **재시작**하면 바로 사용 가능합니다.

---

## 설치 (Windows)

CMD 또는 PowerShell에서 아래 명령어를 실행합니다:

```bat
git clone https://github.com/cjLee-cmd/jun-skills-hwpx2hwpx.git %USERPROFILE%\jun-skills-hwpx2hwpx
%USERPROFILE%\jun-skills-hwpx2hwpx\install.bat
```

---

## 사용법

### AI 도구에서 사용

설치 후 Claude Code, Claude Desktop, Gemini 등에서 자연어로 요청하면 됩니다:

```
"report.md 파일을 한글 문서로 변환해줘"
"이 마크다운을 HWPX로 만들어줘. 제목은 '분석 보고서'"
```

### CLI 직접 실행

```bash
cd ~/jun-skills-hwpx2hwpx

# 기본 변환
uv run python scripts/md2hwpx.py input.md output.hwpx

# 제목, 작성자 지정
uv run python scripts/md2hwpx.py input.md output.hwpx --title "보고서 제목" --author "작성자"

# 커스텀 템플릿 사용
uv run python scripts/md2hwpx.py input.md output.hwpx --skeleton /path/to/Skeleton.hwpx
```

---

## MCP 도구

| 도구 | 설명 |
|------|------|
| `convert_md_to_hwpx` | Markdown 파일을 HWPX로 변환 |

### 매개변수

| 매개변수 | 필수 | 설명 |
|---------|------|------|
| `input_md` | O | 입력 .md 파일의 절대 경로 |
| `output_hwpx` | O | 출력 .hwpx 파일의 절대 경로 |
| `title` | X | 문서 제목 (표지, 머릿글에 표시) |
| `author` | X | 문서 작성자 (표지에 표시) |
| `language` | X | 문서 언어 코드 (기본값: "ko") |

---

## 문의

이슈는 [GitHub Issues](https://github.com/cjLee-cmd/jun-skills-hwpx2hwpx/issues)에 등록해 주세요.
