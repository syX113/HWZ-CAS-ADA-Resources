"""Führt ein Notebook aus und meldet Fehler (für die Prüfung der Lösungen).

Aufruf:  python -m tools.run_notebook <pfad.ipynb> [--inplace]
"""
from __future__ import annotations

import sys
from pathlib import Path

import nbformat
from nbclient import NotebookClient


def run(path: Path, inplace: bool = False) -> None:
    notebook = nbformat.read(path, as_version=4)
    nbformat.validator.normalize(notebook)
    client = NotebookClient(notebook, timeout=600, kernel_name="python3", record_timing=False,
                            resources={"metadata": {"path": str(path.parent)}})
    client.execute()
    if inplace:
        nbformat.write(notebook, path)
    for cell in notebook.cells:
        if cell.cell_type == "code":
            for output in cell.get("outputs", []):
                if output.get("name") == "stdout":
                    sys.stdout.write(output.get("text", ""))
    print(f"\nOK: {path}")


if __name__ == "__main__":
    run(Path(sys.argv[1]), inplace="--inplace" in sys.argv)
