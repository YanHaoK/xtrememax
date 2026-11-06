"""Record a safe summary of a saved plan, without exporting state or secret values."""
import argparse
from collections import Counter
import hashlib
import json
import os
from pathlib import Path
import subprocess

ROOT=Path(__file__).resolve().parents[1]


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--plan',type=Path,default=ROOT/'school-cloud-platform/review.tfplan')
    args=parser.parse_args()
    plan=args.plan.resolve()
    result=subprocess.run([os.environ.get('TERRAFORM_BIN','terraform'), 'show','-json',str(plan)],
                          cwd=ROOT/'school-cloud-platform',capture_output=True,text=True,check=True)
    data=json.loads(result.stdout)
    actions=Counter('/'.join(r['change']['actions']) for r in data.get('resource_changes',[]))
    values={k:v['value'] for k,v in data.get('variables',{}).items()}
    selected=['region','availability_zones','origin_domain_name','hosted_zone_id','db_multi_az','db_instance_class','desired_capacity','single_nat_gateway','setup_mode']
    lines=['# Saved authenticated-plan snapshot','',
           'Source: user-generated saved plan, decoded locally with Terraform show. No apply was run.',
           'This is evidence of the recorded snapshot only. It is not proof that the present source matches it, that resource creation is authorized, or that runtime tests passed.','',
           f"- Plan timestamp (UTC): `{data.get('timestamp','not recorded')}`",
           f"- Terraform version: `{data.get('terraform_version','unknown')}`",
           f"- Saved-plan SHA-256: `{hashlib.sha256(plan.read_bytes()).hexdigest()}`",
           f'- Actions: `{json.dumps(dict(actions),sort_keys=True)}`','',
           '## Selected non-secret inputs','','```json',
           json.dumps({key:values.get(key) for key in selected},indent=2),'```','',
           '## Limitations','',
           '- The example origin hostname cannot validate ACM DNS or serve as a real HTTPS origin.',
           '- Account service restrictions, quota capacity, bootstrap, SQL initialization, EFS mounting, scaling, TLS, failover and restore are not proven by a plan.',
           '- Full plan/state JSON and binary plans are excluded from the submission. Only this selected summary is exported.',
           '- Regenerate the plan and rerun this recorder after source or input changes.','']
    output=ROOT/'docs/evidence/authenticated-plan-review.md'
    output.parent.mkdir(parents=True,exist_ok=True)
    output.write_text('\n'.join(lines),encoding='utf-8')
    print('Saved selected plan evidence:',output)


if __name__=='__main__':
    main()
