#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["fastmcp"]
# ///
"""MCP server for MD2HWPX - Markdown to HWPX converter.

Exposes the md2hwpx converter as an MCP tool for Claude Desktop.
Run via: uv run scripts/mcp_server.py
"""

import sys
import os

# Add scripts directory to path so we can import md2hwpx
SCRIPTS_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, SCRIPTS_DIR)

from fastmcp import FastMCP

mcp = FastMCP(
    "md2hwpx",
    instructions=(
        "Markdown to HWPX (Hangul Word Processor) converter. "
        "Converts .md files into .hwpx documents that open natively in Hancom Hangul. "
        "Supports headings, tables, code blocks, lists, blockquotes, bold, "
        "cover page, page headers/footers, and heading auto-numbering."
    ),
)


@mcp.tool()
def convert_md_to_hwpx(
    input_md: str,
    output_hwpx: str,
    title: str = "",
    author: str = "Claude Desktop",
    language: str = "ko",
) -> str:
    """Convert a Markdown file to HWPX format.

    Args:
        input_md: Absolute path to the input .md file.
        output_hwpx: Absolute path for the output .hwpx file.
        title: Document title (shown on cover page and page header). Defaults to filename.
        author: Document author (shown on cover page).
        language: Document language code (default: "ko").

    Returns:
        Success message with output file path and size.
    """
    from md2hwpx import convert

    if not os.path.isabs(input_md):
        return f"Error: input_md must be an absolute path. Got: {input_md}"
    if not os.path.isabs(output_hwpx):
        return f"Error: output_hwpx must be an absolute path. Got: {output_hwpx}"
    if not os.path.exists(input_md):
        return f"Error: input file not found: {input_md}"

    try:
        convert(
            input_md=input_md,
            output_hwpx=output_hwpx,
            title=title or None,
            author=author,
            language=language,
        )
        size = os.path.getsize(output_hwpx)
        size_kb = size / 1024
        return f"Success! HWPX saved: {output_hwpx} ({size_kb:.1f} KB)"
    except Exception as e:
        return f"Error during conversion: {e}"


if __name__ == "__main__":
    mcp.run()
