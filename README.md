# oci-vault-secrets-rotation

Secret lifecycle management with the OCI **Vault** built-in service: a KMS
vault and AES key, a secret with automatic **scheduled rotation** driven by an
OCI Function, content-retrieval blocking on expiry, least-privilege IAM, and a
Monitoring alarm on rotation-function errors. Plus a dependency-free Python
auditor that checks a secret policy JSON against rotation guardrails.

## Deployment status (read this first)

Nothing in this repo has been applied to a live OCI tenancy. What has actually
run, in CI and locally:

- 24 Python unit + hygiene tests (`python -m unittest discover -s tests`)
- `terraform fmt -check -recursive`, `init -backend=false`, `validate`
- 7 offline `terraform test` runs against a mocked provider (no cloud calls)

The Python auditor runs offline against JSON documents. The bundled
`fn/sample_secret_policy.json` is a SIMULATED, hand-written sample, clearly
labeled as such. The Terraform secret content is a placeholder, not a real
credential. Real deployment waits on tenancy credentials and explicit
approval; see the bottom of this README.

## Architecture

```
KMS vault (DEFAULT) -> AES-256 key -> Vault secret
                                          | rotation_config (every 30 days)
                                          v
                                  Rotation function (OCI Functions)
                                          | errors
                                          v
                          Monitoring alarm -> ONS topic -> email
```

| Module | Resources |
|---|---|
| `vault` | KMS vault, AES-256 key, secret with rotation + expiry rules |
| `rotation_fn` | Functions application + rotation function (container image) |
| `iam` | dynamic group + policy scoped to the rotation function |
| `monitoring` | ONS topic + CRITICAL alarm on function invocation errors |

## Python tool: secret policy auditor

`fn/audit/secret_policy_auditor.py` validates a secret policy document:
rotation enabled with a sane interval, expiry rule present, retrieval blocked
on expiry, content is base64, no plaintext markers. Pure standard library,
no OCI SDK.

```sh
python fn/audit/secret_policy_auditor.py < fn/sample_secret_policy.json
```

## CI

GitHub Actions (`.github/workflows/ci.yml`) runs the Python test matrix
(3.10-3.12) and the Terraform gates above. Everything runs with no cloud
credentials.

## Real deployment path (not done yet)

1. Build and push the rotation function image to OCIR, note the digest.
2. Fill `terraform/environments/dev/terraform.tfvars` from `.example` (never commit it).
3. `terraform -chdir=terraform/environments/dev init && apply` with your own tenancy.
4. Only after a verified `apply` may anyone claim this is deployed. No Oracle
   confidential code or customer data is used anywhere in this repo.
