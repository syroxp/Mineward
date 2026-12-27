"""Collect copyright and licensing texts of bundled libraries for binary redistribution."""
from pathlib import Path
import shutil,sys
root=Path(__file__).resolve().parents[1]/'engine'
out=Path(sys.argv[1])/'componentes'
for parent in ['irr','lib','doc','fonts']:
    for p in (root/parent).rglob('*'):
        if p.is_file() and any(k in p.name.lower() for k in ['license','licence','copying','copyright','lgpl','ofl','authors']):
            target=out/p.relative_to(root)
            target.parent.mkdir(exist_ok=True,parents=True)
            shutil.copyfile(p,target)
