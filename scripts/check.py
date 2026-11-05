"""Run credential-free validation and mock plan tests. Does not apply resources."""
from pathlib import Path
import os
import subprocess
import sys
import shutil

ROOT = Path(__file__).resolve().parents[1]
TF = os.environ.get('TERRAFORM_BIN', 'terraform')
DEPLOYMENT_ROOTS = [ROOT / 'school-cloud-platform']


def run(args, cwd=ROOT):
    print('\n>>>', ' '.join(str(arg) for arg in args), flush=True)
    subprocess.run(args, cwd=cwd, check=True)


def main():
    run([TF, 'fmt', '-check', '-recursive'])
    run([sys.executable, '-m', 'unittest', 'discover', '-s', 'tests/python', '-v'])
    if not DEPLOYMENT_ROOTS:
        raise SystemExit('No deployment roots found.')
    for folder in [*DEPLOYMENT_ROOTS, *sorted((ROOT / 'modules').iterdir()), ROOT / 'bootstrap/state']:
        if not folder.is_dir():
            continue
        lock = folder / '.terraform.lock.hcl'
        temporary_lock = folder not in DEPLOYMENT_ROOTS and not lock.exists()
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
