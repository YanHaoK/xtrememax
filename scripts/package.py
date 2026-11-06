"""Create a submission ZIP from a strict source/evidence allow-list."""
import argparse
import hashlib
from pathlib import Path
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def include(file):
    rel = file.relative_to(ROOT)
    if any(part in {'.terraform', '.git', '__pycache__'} for part in rel.parts):
        return False
    if file.name == '.terraform.lock.hcl':
        return rel.parts[0] in {'school-cloud-platform', 'examples'} or rel.as_posix() == 'bootstrap/state/.terraform.lock.hcl'
    if rel.parts[0] == 'build':
        return rel.as_posix() in {'build/db-bootstrap.zip', 'build/manifest.json'}
    if file.name in {'terraform.tfvars', 'backend.hcl'} or '.tfstate' in file.name or file.suffix == '.tfplan':
        return False
    return file.name == '.gitignore' or file.suffix in {'.tf', '.md', '.py', '.php', '.sh', '.tftpl', '.conf', '.example', '.yml'} or file.name.endswith('.tftest.hcl') or (rel.parts[:2] == ('docs', 'evidence') and file.suffix == '.txt')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', type=Path, default=ROOT.parent / 'xtremax-cloud-engineer.zip')
    args = parser.parse_args()
    if not (ROOT / 'build/db-bootstrap.zip').exists():
        raise SystemExit('Run scripts/prepare.py before packaging.')
    files = sorted(file for file in ROOT.rglob('*') if file.is_file() and include(file))
    with zipfile.ZipFile(args.output, 'w', zipfile.ZIP_DEFLATED) as archive:
        for file in files:
            archive.write(file, 'xtremax-cloud-engineer/' + file.relative_to(ROOT).as_posix())
    with zipfile.ZipFile(args.output) as archive:
        if archive.testzip() is not None:
            raise RuntimeError('ZIP integrity check failed')
    digest = hashlib.sha256(args.output.read_bytes()).hexdigest()
    args.output.with_suffix('.zip.sha256').write_text(digest+'  '+args.output.name+'\n', encoding='utf-8')
    print(f'Packaged {len(files)} files: {args.output} ({args.output.stat().st_size:,} bytes)')


if __name__ == '__main__':
    main()
