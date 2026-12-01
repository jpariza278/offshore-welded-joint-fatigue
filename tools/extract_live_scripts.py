"""Export code cells and saved figures from the original MATLAB Live Scripts.

The .m exports are for readable GitHub diffs. The original .mlx files remain the
source record; this tool does not repair or reinterpret their calculations.
"""

from __future__ import annotations

import base64
from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile


ROOT = Path(__file__).resolve().parents[1]
WORD_NS = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
W = f"{{{WORD_NS}}}"

CODE_EXPORTS = {
    "matlab/live/project1/Projet.mlx": "matlab/readable/project1_temporal.m",
    "matlab/live/project2/Project_2_vibal_yo.mlx": "matlab/readable/project2_spectral.m",
    "matlab/live/project1/DSP.mlx": "matlab/readable/DSP.m",
    "matlab/live/project1/time_format_conversion.mlx":
        "matlab/readable/time_format_conversion.m",
}

FIGURE_EXPORTS = {
    "matlab/live/project1/Projet.mlx": [
        "figures/project1_psd.png",
        "figures/project1_stress_signals.png",
    ],
    "matlab/live/project2/Project_2_vibal_yo.mlx": [
        "figures/project2_sea_state4_psd.png",
    ],
}


def code_cells(source: Path) -> list[tuple[str, str]]:
    with zipfile.ZipFile(source) as archive:
        root = ET.fromstring(archive.read("matlab/document.xml"))
    cells: list[tuple[str, str]] = []
    heading = ""
    for paragraph in root.iter(f"{W}p"):
        style = paragraph.find(f"{W}pPr/{W}pStyle")
        kind = style.attrib.get(f"{W}val") if style is not None else None
        content = "".join(node.text or "" for node in paragraph.iter(f"{W}t"))
        if kind == "heading":
            heading = content.strip()
        elif kind == "code" and content.strip():
            cells.append((heading, content.replace("\r\n", "\n").rstrip()))
    return cells


def export_code(source_name: str, target_name: str) -> None:
    source = ROOT / source_name
    target = ROOT / target_name
    cells = code_cells(source)
    lines = [
        f"% Code cells transcribed from {source_name} for GitHub readability.",
        "% Original calculations retained; see the README for limitations.",
        "",
    ]
    for index, (heading, body) in enumerate(cells, start=1):
        if heading:
            lines.append(f"%% {heading}")
        elif index > 1:
            lines.append("%%")
        lines.extend([body, ""])
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("\n".join(lines), encoding="utf-8")
    print(f"{target_name}: {len(cells)} code cells")


def export_figures(source_name: str, target_names: list[str]) -> None:
    source = ROOT / source_name
    with zipfile.ZipFile(source) as archive:
        root = ET.fromstring(archive.read("matlab/output.xml"))
    uris = [
        node.text for node in root.iter()
        if node.tag.endswith("figureUri") and (node.text or "").startswith("data:image/png;base64,")
    ]
    if len(uris) != len(target_names):
        raise ValueError(f"Expected {len(target_names)} figures in {source_name}; found {len(uris)}")
    for name, uri in zip(target_names, uris):
        target = ROOT / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(base64.b64decode(uri.split(",", 1)[1]))
        print(f"{name}: {target.stat().st_size} bytes")


if __name__ == "__main__":
    for source_name, target_name in CODE_EXPORTS.items():
        export_code(source_name, target_name)
    for source_name, target_names in FIGURE_EXPORTS.items():
        export_figures(source_name, target_names)
