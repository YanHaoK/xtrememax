# Saved authenticated-plan snapshot

Source: user-generated saved plan, decoded locally with Terraform show. No apply was run.
This is evidence of the recorded snapshot only. It is not proof that the present source matches it, that resource creation is authorized, or that runtime tests passed.

- Plan timestamp (UTC): `2026-11-05T14:47:26Z`
- Terraform version: `1.13.5`
- Saved-plan SHA-256: `cfa0fc246ea339df50f9635aaa827891b9e68b93fdf9dac33bc4b75591c3e8cc`
- Actions: `{"create": 79}`

## Selected non-secret inputs

```json
{
  "region": "ap-southeast-2",
  "availability_zones": [
    "ap-southeast-2a",
    "ap-southeast-2b"
  ],
  "origin_domain_name": "origin.school.example.org",
  "hosted_zone_id": null,
  "db_multi_az": false,
  "db_instance_class": "db.t4g.micro",
  "desired_capacity": 2,
  "single_nat_gateway": false,
  "setup_mode": true
}
```

## Limitations

- The example origin hostname cannot validate ACM DNS or serve as a real HTTPS origin.
- Account service restrictions, quota capacity, bootstrap, SQL initialization, EFS mounting, scaling, TLS, failover and restore are not proven by a plan.
- Full plan/state JSON and binary plans are excluded from the submission. Only this selected summary is exported.
- Regenerate the plan and rerun this recorder after source or input changes.
