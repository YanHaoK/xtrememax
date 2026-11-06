"""Build the private database initializer locally; no AWS credentials or mutations."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def main():
    build = ROOT / 'build'
    build.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='school-db-init-') as directory:
        stage = Path(directory)
        subprocess.run([sys.executable, '-m', 'pip', 'install', '--disable-pip-version-check',
                        '--no-compile', '--no-deps', '--only-binary=:all:', '--target', str(stage),
                        'PyMySQL==1.1.2'], check=True)
        (stage / 'handler.py').write_bytes((ROOT / 'school-cloud-platform/bootstrap/database/handler.py').read_bytes())
        ca = urllib.request.urlopen('https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem', timeout=30).read()
        if b'-----BEGIN CERTIFICATE-----' not in ca:
            raise ValueError('Invalid RDS CA response')
        (stage / 'global-bundle.pem').write_bytes(ca)
        archive = build / 'db-bootstrap.zip'
        with zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED) as zipped:
            for file in sorted(stage.rglob('*')):
                if file.is_file() and '__pycache__' not in file.parts:
                    info = zipfile.ZipInfo(file.relative_to(stage).as_posix(), date_time=(2026, 1, 1, 0, 0, 0))
                    info.compress_type = zipfile.ZIP_DEFLATED
                    info.external_attr = 0o100644 << 16
                    zipped.writestr(info, file.read_bytes())
        manifest = {
            'pymysql': '1.1.2',
            'ca_url': 'https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem',
            'ca_sha256': hashlib.sha256(ca).hexdigest(),
            'archive_sha256': hashlib.sha256(archive.read_bytes()).hexdigest(),
        }
        (build / 'manifest.json').write_text(json.dumps(manifest, indent=2)+'\n', encoding='utf-8')
        print('Prepared', archive)


if __name__ == '__main__':
    main()
