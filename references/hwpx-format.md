# HWPX Format Reference

## Overview

HWPX is a ZIP-based open document format following OWPML (KS X 6101), used by Hancom's Hangul Word Processor. It replaces the proprietary binary .hwp format.

## ZIP Structure

```
document.hwpx (ZIP archive)
├── mimetype                    # "application/hwp+zip" (STORED, must be first entry)
├── version.xml                 # HWPX version info
├── settings.xml                # Editor settings
├── Contents/
│   ├── content.hpf            # Package metadata (OPF manifest)
│   ├── header.xml             # Document head: fonts, charProperties, paraProperties, styles, borderFills
│   └── section0.xml           # Document body: paragraphs, tables, images
├── META-INF/
│   ├── container.xml          # Root container
│   ├── manifest.xml           # File manifest
│   └── container.rdf          # RDF metadata
└── Preview/
    └── PrvText.txt            # Plain text preview
```

## XML Namespaces

| Prefix | URI | Purpose |
|--------|-----|---------|
| hp | http://www.hancom.co.kr/hwpml/2011/paragraph | Paragraphs, runs, tables |
| hs | http://www.hancom.co.kr/hwpml/2011/section | Section root |
| hh | http://www.hancom.co.kr/hwpml/2011/head | Header: fonts, charPr, paraPr, styles, borderFills |
| hc | http://www.hancom.co.kr/hwpml/2011/core | Core: fills, colors |
| ha | http://www.hancom.co.kr/hwpml/2011/app | Application metadata |
| hpf | http://www.hancom.co.kr/schema/2011/hpf | Package format |
| opf | http://www.idpf.org/2007/opf/ | OPF packaging |

## Units

- **HWPUNIT**: 1/7200 inch (A4: width=59528, height=84186)
- **charPr height**: 1/10 pt (e.g., 1000 = 10pt, 2200 = 22pt)
- **margins**: HWPUNIT (e.g., 8504 = ~30mm)

## Key XML Elements

### header.xml

```xml
<hh:head>
  <hh:beginNum ... />
  <hh:refList>
    <hh:fontfaces itemCnt="7">         <!-- Font family definitions -->
    <hh:borderFills itemCnt="N">       <!-- Border and fill styles -->
    <hh:charProperties itemCnt="N">    <!-- Character formatting -->
    <hh:tabProperties itemCnt="N">
    <hh:numberings itemCnt="N">
    <hh:paraProperties itemCnt="N">    <!-- Paragraph formatting -->
    <hh:styles itemCnt="N">            <!-- Named styles -->
    <hh:memoProperties itemCnt="N">
  </hh:refList>
</hh:head>
```

### section0.xml

```xml
<hs:sec xmlns:...>
  <hp:p id="..." paraPrIDRef="0" styleIDRef="0" pageBreak="0" columnBreak="0" merged="0">
    <hp:run charPrIDRef="0">
      <hp:secPr ...>                   <!-- Section properties (MUST be in first paragraph) -->
      <hp:ctrl><hp:colPr .../></hp:ctrl>
    </hp:run>
    <hp:run charPrIDRef="0"><hp:t/></hp:run>
  </hp:p>
  <!-- Content paragraphs follow -->
</hs:sec>
```

### Paragraph Structure

```xml
<hp:p id="ID" paraPrIDRef="0" styleIDRef="0" pageBreak="0" columnBreak="0" merged="0">
  <hp:run charPrIDRef="CPR_ID">
    <hp:t>Text content</hp:t>
  </hp:run>
</hp:p>
```

### Table Structure

Tables are placed INSIDE `hp:run` within `hp:p` (not directly under `hs:sec`).

```xml
<hp:p id="..." paraPrIDRef="0" styleIDRef="0" pageBreak="0" columnBreak="0" merged="0">
  <hp:run charPrIDRef="0">
    <hp:tbl id="..." zOrder="N" numberingType="TABLE"
            textWrap="TOP_AND_BOTTOM" textFlow="BOTH_SIDES" lock="0"
            dropcapstyle="None" pageBreak="CELL" repeatHeader="1"
            rowCnt="R" colCnt="C" cellSpacing="0"
            borderFillIDRef="3" noAdjust="0">
      <hp:sz width="W" widthRelTo="ABSOLUTE" height="H" heightRelTo="ABSOLUTE" protect="0"/>
      <hp:pos treatAsChar="1" affectLSpacing="0" flowWithText="1"
              allowOverlap="0" holdAnchorAndSO="0" vertRelTo="PARA"
              horzRelTo="PARA" vertAlign="TOP" horzAlign="LEFT"
              vertOffset="0" horzOffset="0"/>
      <hp:outMargin left="141" right="141" top="141" bottom="141"/>
      <hp:inMargin left="510" right="510" top="141" bottom="141"/>
      <hp:tr>
        <hp:tc name="" header="0|1" hasMargin="1"
               protect="0" editable="0" dirty="0" borderFillIDRef="3|4">
          <hp:subList id="" textDirection="HORIZONTAL" lineWrap="BREAK"
                      vertAlign="CENTER" linkListIDRef="0" linkListNextIDRef="0"
                      textWidth="0" textHeight="0" hasTextRef="0" hasNumRef="0">
            <hp:p id="..." paraPrIDRef="0" styleIDRef="0"
                  pageBreak="0" columnBreak="0" merged="0">
              <hp:run charPrIDRef="0"><hp:t>cell text</hp:t></hp:run>
            </hp:p>
          </hp:subList>
          <hp:cellAddr colAddr="C" rowAddr="R"/>
          <hp:cellSpan colSpan="1" rowSpan="1"/>
          <hp:cellSz width="W" height="850"/>
          <hp:cellMargin left="357" right="357" top="141" bottom="141"/>
        </hp:tc>
      </hp:tr>
    </hp:tbl>
  </hp:run>
</hp:p>
```

### borderFill (for tables)

```xml
<!-- Data cell borders -->
<hh:borderFill id="3" threeD="0" shadow="0" centerLine="NONE" breakCellSeparateLine="0">
  <hh:slash type="NONE" Crooked="0" isCounter="0"/>
  <hh:backSlash type="NONE" Crooked="0" isCounter="0"/>
  <hh:leftBorder type="SOLID" width="0.12 mm" color="#000000"/>
  <hh:rightBorder type="SOLID" width="0.12 mm" color="#000000"/>
  <hh:topBorder type="SOLID" width="0.12 mm" color="#000000"/>
  <hh:bottomBorder type="SOLID" width="0.12 mm" color="#000000"/>
  <hh:diagonal type="SOLID" width="0.1 mm" color="#000000"/>
</hh:borderFill>

<!-- Header cell with gray background -->
<hh:borderFill id="4" ...>
  <!-- same borders -->
  <hc:fillBrush>
    <hc:winBrush faceColor="#E8E8E8" hatchColor="#999999" alpha="0"/>
  </hc:fillBrush>
</hh:borderFill>
```

### charPr (Character Properties)

**CRITICAL**: Bold and italic are CHILD ELEMENTS (`<hh:bold/>`, `<hh:italic/>`), NOT attributes.
They are placed between `<hh:offset>` and `<hh:underline>`.

```xml
<hh:charPr id="ID" height="1000" textColor="#000000"
           shadeColor="none" useFontSpace="0" useKerning="0" symMark="NONE"
           borderFillIDRef="2">
  <hh:fontRef hangul="0" latin="0" hanja="0" japanese="0" other="0" symbol="0" user="0"/>
  <hh:ratio hangul="100" latin="100" hanja="100" japanese="100" other="100" symbol="100" user="100"/>
  <hh:spacing hangul="0" latin="0" hanja="0" japanese="0" other="0" symbol="0" user="0"/>
  <hh:relSz hangul="100" latin="100" hanja="100" japanese="100" other="100" symbol="100" user="100"/>
  <hh:offset hangul="0" latin="0" hanja="0" japanese="0" other="0" symbol="0" user="0"/>
  <hh:bold/>          <!-- OPTIONAL: insert for bold text -->
  <hh:italic/>        <!-- OPTIONAL: insert for italic text -->
  <hh:underline type="NONE" shape="SOLID" color="#000000"/>
  <hh:strikeout shape="NONE" color="#000000"/>
  <hh:outline type="NONE"/>
  <hh:shadow type="NONE" color="#C0C0C0" offsetX="10" offsetY="10"/>
</hh:charPr>
```

## Important Notes

- **mimetype**: Must be the first ZIP entry, stored uncompressed (`ZIP_STORED`)
- **hp:linesegarray**: Should be OMITTED for programmatically generated content
- **hp:secPr**: Must be in the first paragraph's first run
- **treatAsChar="1"**: Makes tables flow inline with text
- **itemCnt**: Must match the actual number of child elements in collections
- **borderFillIDRef**: References in charPr and tc point to hh:borderFill ids
- **charPrIDRef**: References in hp:run point to hh:charPr ids
- **paraPrIDRef**: References in hp:p point to hh:paraPr ids
- **hp:caption**: Table caption element placed inside `<hp:tbl>` after `<hp:inMargin>` and before `<hp:tr>`. Structure: `<hp:caption side="BOTTOM" fullSz="0" width="W" gap="850" lastWidth="W"><hp:subList ...><hp:p ...><hp:run ...><hp:t>caption text</hp:t></hp:run></hp:p></hp:subList></hp:caption>`
- **H2 page breaks**: H2 headings use `pageBreak="1"` to always start on a new page

## Skeleton.hwpx

The Skeleton.hwpx template (included in the `hwpx` Python package) provides:
- 7 fontface categories (HANGUL, LATIN, HANJA, JAPANESE, OTHER, SYMBOL, USER)
- 2 fonts per category: id=0 함초롬돋움, id=1 함초롬바탕
- 2 borderFills (default)
- 7 charProperties (id 0-6)
- 20 paraProperties
- 23 styles
- A single empty section paragraph with secPr

The md2hwpx.py script extends this with:
- 3 additional fonts per category: id=2 나눔고딕, id=3 나눔고딕 ExtraBold, id=4 나눔고딕 Bold
- Modified default charPr id=0: 11pt 나눔고딕 (was 10pt 함초롬바탕)
- 2 additional borderFills (id 3-4) for table cells and headers
- 9 additional charProperties (id 7-15):
  - id=7: H1 (14pt, `<hh:bold/>`, #1A1A2E, 나눔고딕 ExtraBold)
  - id=8: H2 (13pt, `<hh:bold/>`, #2E74B5, 나눔고딕 ExtraBold)
  - id=9: H3 (12pt, `<hh:bold/>`, #333333, 나눔고딕 ExtraBold)
  - id=10: Bold body (11pt, `<hh:bold/>`, #000000, 나눔고딕 Bold)
  - id=11: Code (10pt, #555555, 나눔고딕)
  - id=12: Table header (10pt, `<hh:bold/>`, #000000, 나눔고딕 Bold)
  - id=13: Blockquote (10.5pt, `<hh:italic/>`, #666666, 나눔고딕)
  - id=14: H4 (11pt, `<hh:bold/>`, #000000, 나눔고딕 ExtraBold)
  - id=15: Table data (10pt, #000000, 나눔고딕)
- Heading auto-numbering: H2=1., H3=1.1, H4=1.1.1
- H2 page break: H2 headings always start on a new page (`pageBreak="1"`)
- Horizontal rules (`---`): ignored (no page break)
- Table cell text: 10pt default (header Bold, data Regular)
- Table cell margins: 1.2mm (340 HWPUNIT) all sides
- Table captions: `[표 N] last_heading_text` via `<hp:caption side="BOTTOM">` element
