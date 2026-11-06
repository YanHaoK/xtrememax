"""Run credential-free validation and mock plan tests. Does not apply resources."""
from pathlib import Path
import os
import subprocess
import sys
import shutil

ROOT = Path(__file__).resolve().parents[1]
TF = os.environ.get('TERRAFORM_BIN', 'terraform')
DEPLOYMENT_ROOTS = [ROOT / 'school-cloud-platform', *sorted(path.parent for path in (ROOT / 'examples').rglob('main.tf'))]


def run(args, cwd=ROOT):
    print('\n>>>', ' '.join(str(arg) for arg in args), flush=True)
    subprocess.run(args, cwd=cwd, check=True)


def main():
    forbidden = ['wordpress', 'wp-content', 'wordpress_app', 'healthz.php', 'dbadmin']
    for file in (ROOT / 'modules').rglob('*'):
        if file.is_file() and file.suffix in {'.tf', '.hcl', '.md'}:
            text = file.read_text(encoding='utf-8').lower()
            if any(term in text for term in forbidden):
                raise SystemExit(f'Application-specific content in shared module: {file}')
    run([TF, 'fmt', '-check', '-recursive'])
    run([sys.executable, '-m', 'unittest', 'discover', '-s', 'tests/python', '-v'])
    if not DEPLOYMENT_ROOTS:
        raise SystemExit('No deployment roots found.')
    for folder in [*DEPLOYMENT_ROOTS, *sorted((ROOT / 'modules').iterdir()), ROOT / 'bootstrap/state']:
        if not folder.is_dir():
            continue
        lock = folder / '.terraform.lock.hcl'
        temporary_lock = not lock.exists()
        if temporary_lock:
            shutil.copyfile(DEPLOYMENT_ROOTS[0] / '.terraform.lock.hcl', lock)
        try:
            run([TF, 'init', '-backend=false', '-input=false', '-no-color'], folder)
            run([TF, 'validate', '-no-color'], folder)
            if (folder / 'tests').exists():
                run([TF, 'test', '-no-color'], folder)
        finally:
            if temporary_lock:
                lock.unlink()


if __name__ == '__main__':
    main()
