#!/usr/bin/env bash
# Builds chargecheck.plasmoid for a GitHub release. Needs only Python, which the widget uses anyway.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
python3 - <<'PY'
from pathlib import Path
import zipfile

package, output = Path("package"), Path("chargecheck.plasmoid")
with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:
    for path in sorted(package.rglob("*")):
        if path.is_file() and "__pycache__" not in path.parts and path.suffix != ".pyc":
            archive.write(path, path.relative_to(package))
print(output.resolve())
PY
