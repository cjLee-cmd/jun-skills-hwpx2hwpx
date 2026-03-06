---
name: md2hwpx-skills
description: Convert Markdown files to HWPX (Hangul Word Processor Open XML) format with native table support. Use when creating .hwpx documents from markdown content, generating Korean word processor documents, or converting reports/documentation to Hangul format. Handles headings, tables, code blocks, lists, blockquotes, and inline formatting (bold, code).
license: Complete terms in LICENSE.txt
---

# MD2HWPX - Markdown to HWPX Converter

Convert any Markdown file into a valid HWPX document that opens natively in Hancom Hangul Word Processor, with proper native tables, headings, code blocks, and formatted text.

## Quick Start

Run the conversion script directly:

```bash
python scripts/md2hwpx.py input.md output.hwpx
python scripts/md2hwpx.py input.md output.hwpx --title "Document Title" --author "Author Name"
python scripts/md2hwpx.py input.md output.hwpx --skeleton /path/to/Skeleton.hwpx
```

The script auto-detects the Skeleton.hwpx template from:
1. `assets/Skeleton.hwpx` (bundled with this skill)
2. The `hwpx` Python package (`pip install hwpx`)

## Supported Markdown Elements

| Element | Markdown Syntax | HWPX Rendering |
|---------|----------------|----------------|
| Headings | `# H1`, `## H2`, `### H3`, `#### H4` | Auto-numbered styled text |
| Tables | `\| col \| col \|` | Native `hp:tbl` with header row highlighting |
| Code blocks | ` ```code``` ` | 1x1 table, 9pt monospace, 0pt paragraph spacing |
| Bullet lists | `- item` or `* item` | Unicode bullet prefix |
| Numbered lists | `1. item` | Sequential numbering |
| Blockquotes | `> text` | Italic 10.5pt gray text |
| Bold | `**text**` | Bold character property (`<hh:bold/>`) |
| Inline code | `` `code` `` | Same style as surrounding text (inherits context charPr) |
| Horizontal rules | `---` | Ignored (no effect) |
| Empty lines | Blank line | Preserved as empty paragraph |

## Heading Auto-Numbering

Before HWPX conversion, headings are automatically renumbered with hierarchical numbering:

| Level | Format | Example |
|-------|--------|---------|
| H1 | No numbering | `Claude Securities 코드리뷰 리포트` |
| H2 | `1.`, `2.`, ... | `1. 프로젝트 개요`, `2. Executive Summary` |
| H3 | `1.1`, `1.2`, ... | `2.1 전체 이슈 현황`, `3.1 Webhook API 인증 부재` |
| H4 | `1.1.1`, `1.1.2`, ... | `7.2.1 env 처리 방향`, `7.3.1 DoS 공격 체인 분석` |

Existing numbering prefixes (e.g., `1.`, `CRIT-001.`, `MAJ-001.`) are stripped before renumbering. Consecutive blank lines are also deduplicated (at most one kept).

## Batch Conversion (Multiple Files)

When converting multiple markdown files, use subagents to process them in parallel. Each subagent independently runs the conversion script, enabling concurrent HWPX generation.

### Using Task tool with Bash subagents

Launch one Bash subagent per file in a single message for maximum parallelism:

```
# In Claude Code, send a single message with multiple Task tool calls:

Task(subagent_type="Bash", prompt="""
python scripts/md2hwpx.py report_a.md report_a.hwpx --title "Report A"
""")

Task(subagent_type="Bash", prompt="""
python scripts/md2hwpx.py report_b.md report_b.hwpx --title "Report B"
""")

Task(subagent_type="Bash", prompt="""
python scripts/md2hwpx.py report_c.md report_c.hwpx --title "Report C"
""")
```

All three conversions run concurrently and complete independently.

### Example: Converting all discussion files in a directory

```
# 1. Glob for all target markdown files
# 2. Launch parallel Bash subagents for each file:

Task(subagent_type="Bash", name="convert-backend", prompt="""
python scripts/md2hwpx.py review_discussion_backend.md review_discussion_backend.hwpx \
  --title "백엔드 리뷰어 교차 토론" --author "Backend Reviewer"
""")

Task(subagent_type="Bash", name="convert-frontend", prompt="""
python scripts/md2hwpx.py review_discussion_frontend.md review_discussion_frontend.hwpx \
  --title "프론트엔드 리뷰어 교차 토론" --author "Frontend Reviewer"
""")

Task(subagent_type="Bash", name="convert-security", prompt="""
python scripts/md2hwpx.py review_discussion_security.md review_discussion_security.hwpx \
  --title "보안 리뷰어 교차 토론" --author "Security Reviewer"
""")
```

### Key points for parallel conversion

- Each conversion is **stateless** -- no shared state between files, safe to parallelize
- The script modifies the source markdown (preprocessing) before conversion, so each file must be a separate input
- Use `run_in_background=true` on Task calls if you want to continue working while conversions complete
- After all subagents finish, verify output files with `ls -la *.hwpx`

## Programmatic Usage

Import and call `convert()` from Python:

```python
from md2hwpx import convert

convert(
    input_md='report.md',
    output_hwpx='report.hwpx',
    title='My Report',
    author='Team',
    language='ko',
    keywords='report, analysis',
)
```

### Parallel conversion in Python

```python
import concurrent.futures
from md2hwpx import convert

files = [
    ('report_a.md', 'report_a.hwpx', 'Report A'),
    ('report_b.md', 'report_b.hwpx', 'Report B'),
    ('report_c.md', 'report_c.hwpx', 'Report C'),
]

with concurrent.futures.ProcessPoolExecutor() as executor:
    futures = [
        executor.submit(convert, md, hwpx, title=title)
        for md, hwpx, title in files
    ]
    concurrent.futures.wait(futures)
```

## Font and Character Properties

The script registers the following fonts to all 7 fontface categories:

| Font ID | Font Name | Weight | Usage |
|---------|-----------|--------|-------|
| 0 | 함초롬돋움 | Regular | Skeleton default |
| 1 | 함초롬바탕 | Regular | Skeleton default |
| 2 | 나눔고딕 | Regular (6) | Body, code, blockquote |
| 3 | 나눔고딕 ExtraBold | ExtraBold (9) | Headings (H1-H4) |
| 4 | 나눔고딕 Bold | Bold (7) | Inline bold, table header |

### Custom charProperties (id 7-19)

| ID | Purpose | Size | Font | Style |
|----|---------|------|------|-------|
| 0 | Body (default) | 11pt | 나눔고딕 | Plain, #000000 |
| 7 | H1 heading | 24pt | 나눔고딕 ExtraBold | `<hh:bold/>`, #000000 |
| 8 | H2 heading | 13pt | 나눔고딕 ExtraBold | `<hh:bold/>`, #000000 |
| 9 | H3 heading | 12pt | 나눔고딕 ExtraBold | `<hh:bold/>`, #000000 |
| 10 | Bold body | 11pt | 나눔고딕 Bold | `<hh:bold/>`, #000000 |
| 11 | Code | 9pt | 나눔고딕 | Normal, #000000 |
| 12 | Table header | 10pt | 나눔고딕 Bold | `<hh:bold/>`, #000000 |
| 13 | Blockquote | 10.5pt | 나눔고딕 | `<hh:italic/>`, #000000 |
| 14 | H4 heading | 11pt | 나눔고딕 ExtraBold | `<hh:bold/>`, #000000 |
| 15 | Table data | 10pt | 나눔고딕 | Plain, #000000 |
| 16 | Cover page info | 12pt | 나눔고딕 | Plain, #000000 |
| 17 | Source/출처 | 8pt | 나눔고딕 | Plain, #000000 |
| 18 | Page header | 9pt | 나눔고딕 | `<hh:italic/>`, #666666 |
| 19 | Page footer | 9pt | 나눔고딕 | Plain, #000000 |

**CRITICAL**: Bold and italic in HWPX are `<hh:bold/>` and `<hh:italic/>` **child elements** of `<hh:charPr>`, placed between `<hh:offset>` and `<hh:underline>`. They are NOT attributes (`bold="1"` does NOT work).

To customize colors or sizes, modify `make_char_pr()` calls in `build_header_xml()`.

## Cover Page

The first page is automatically generated as a cover page:

1. 4 empty lines
2. Document title (H1 style: 24pt bold, from `--title` parameter)
3. `문서 작성자: 주식회사 파워솔루션` (12pt, 0pt paragraph spacing)
4. `문서 작성일: YYYY년 MM월 DD일 HH시 MM분` (12pt, 0pt paragraph spacing, auto-generated)

The first H1 heading from the markdown content is skipped (already on cover page).

## Page Header (머릿글)

Every page (except the cover page) displays the document title as a repeating page header:
- 9pt 나눔고딕, 진한회색 (#666666), 이탤릭, 우측 정렬
- Placed inside `<hp:ctrl><hp:header id="1" applyPageType="BOTH">` in the first paragraph's second `<hp:run>`
- `hideFirstHeader="1"` in `<hp:secPr><hp:visibility>` hides it on the cover page

## Page Footer (바닥글)

Every page (except the cover page) displays a centered page number:
- Format: `- N -` (centered, 9pt 나눔고딕)
- Page number via `<hp:autoNum num="1" numType="PAGE"/>` inside `<hp:ctrl>`
- Placed inside `<hp:ctrl><hp:footer id="2" applyPageType="BOTH">` in the first paragraph's second `<hp:run>`
- `hideFirstFooter="1"` in `<hp:secPr><hp:visibility>` hides it on the cover page

## Bullet List Formatting

Bullet lists (`- item`) use:
- Unicode bullet prefix (U+2022)
- 양쪽 정렬 (JUSTIFY)
- 내어쓰기 20pt (hanging indent: `intent=-2000`, `left=2000`)
- 0pt paragraph spacing (before and after)
- Consecutive bullet groups separated by blank lines are automatically merged

## Source/출처 Formatting

Blockquotes starting with `출처` are rendered at 8pt (charPr 17) instead of the default 10.5pt italic blockquote style.

## Native Table Implementation

Tables are rendered as native HWPX tables (`hp:tbl`), not text-based pipe separators. Key details:

- Table hierarchy: `hp:p > hp:run > hp:tbl > hp:tr > hp:tc > hp:subList > hp:p > hp:run > hp:t`
- Column widths calculated proportionally from max content length
- Header row gets gray background (borderFillIDRef=4)
- Data cells get plain borders (borderFillIDRef=3)
- `treatAsChar="1"` makes tables flow inline with surrounding text
- **Table text**: 10pt default (header=charPr 12 Bold, data=charPr 15 Regular)
- **Cell margins**: 1.2mm (340 HWPUNIT) on all four sides (left, right, top, bottom)
- **Table captions**: Every table gets a bottom caption `[표 N] last_heading_text` via `<hp:caption>` element
- **Empty lines before tables** are automatically removed

## Page Break Rules

- **H2 headings** always start on a new page (`pageBreak="1"` on the `<hp:p>` element)
- **Horizontal rules** (`---`) are ignored (no page break effect)
- Other headings (H1, H3, H4) do not trigger page breaks

## HWPX Format Details

For in-depth HWPX XML structure, namespaces, units, and element details, read [references/hwpx-format.md](references/hwpx-format.md).

## Critical Implementation Notes

- **mimetype**: Must be the first ZIP entry, stored uncompressed (`ZIP_STORED`)
- **hp:secPr**: Section properties must be in the first paragraph's first run
- **hp:linesegarray**: Omit for programmatically generated content (causes validation issues)
- **itemCnt**: Must match actual child element count in `borderFills`, `charProperties`, etc.
- **ID counters**: Use unique incrementing IDs for `hp:p id` and `hp:tbl id` attributes
- **Bold/Italic**: Use `<hh:bold/>` / `<hh:italic/>` child elements, NOT attributes
- **Page breaks**: H2 headings always start new page (`pageBreak="1"` on `<hp:p>`); `---` horizontal rules are ignored
- **Table captions**: `<hp:caption side="BOTTOM">` with `[표 N] heading_text` format, charPrIDRef="15" (10pt)
- **Paragraph spacing**: `<hc:next value="600" unit="HWPUNIT"/>` in paraPr margin for 6pt after
- **Header/Footer placement**: `<hp:header>` and `<hp:footer>` must be wrapped in `<hp:ctrl>` elements inside the first paragraph's second `<hp:run>`, NOT inside `<hp:secPr>`. Structure: `<hp:run><hp:ctrl><hp:header>...</hp:header></hp:ctrl><hp:ctrl><hp:footer>...</hp:footer></hp:ctrl><hp:t/></hp:run>`
- **Auto page number**: `<hp:autoNum num="1" numType="PAGE"/>` inside `<hp:ctrl>` within a footer run

## Resources

### scripts/
- `md2hwpx.py` - Main conversion script (CLI + importable `convert()` function)

### references/
- `hwpx-format.md` - Complete HWPX XML format reference (namespaces, elements, units, table structure)

### assets/
- `Skeleton.hwpx` - Base HWPX template from the `hwpx` Python package (fontfaces, default styles, section structure)
