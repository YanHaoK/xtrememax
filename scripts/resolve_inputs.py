"""Read-only: resolve an AL2023 AMI and immutable official WordPress image digest."""
import argparse
import json
import subprocess
import urllib.request


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--region', default='ap-southeast-2')
    parser.add_argument('--profile')
    parser.add_argument('--wordpress-tag', default='php8.3-apache')
    args = parser.parse_args()
    cmd = ['aws', 'ssm', 'get-parameter', '--name',
           '/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64',
           '--region', args.region, '--query', 'Parameter.Value', '--output', 'text']
    if args.profile:
        cmd.extend(['--profile', args.profile])
    ami = subprocess.check_output(cmd, text=True).strip()
    with urllib.request.urlopen('https://auth.docker.io/token?service=registry.docker.io&scope=repository:library/wordpress:pull', timeout=30) as response:
        token = json.load(response)['token']
    request = urllib.request.Request(
        'https://registry-1.docker.io/v2/library/wordpress/manifests/' + args.wordpress_tag,
        headers={
            'Authorization':'Bearer '+token,
            'Accept':'application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json',
        },
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        digest = response.headers['Docker-Content-Digest']
        index = json.load(response)
    if not any(m.get('platform', {}).get('architecture') == 'amd64' and m.get('platform', {}).get('os') == 'linux' for m in index.get('manifests', [])):
        raise ValueError('Selected image index does not contain Linux amd64')
    print('# Read-only resolution. Review and copy these values into terraform.tfvars.')
    print('ami_id = '+json.dumps(ami))
    print('wordpress_image = '+json.dumps('wordpress@'+digest))


if __name__ == '__main__':
    main()
