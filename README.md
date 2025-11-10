# Portfolio on Amazon ECS Fargate

Static Nginx site packaged as a container image and deployed with Terraform to an HTTPS Application Load Balancer fronting an ECS Fargate service. Use the included Make targets to build, push, and roll updates end-to-end.

## Repository layout

- `app/` – static assets, custom Nginx config, and Dockerfile (non-root, Alpine base).
- `terraform/` – ECR repository, VPC + networking, Application Load Balancer, ACM/Route 53, ECS cluster/service, and IAM roles.
- `ci/` – GitHub Actions workflow that runs docker builds, pushes to ECR, and executes a Terraform plan.
- `Makefile` – helper targets for image builds, pushes, and Terraform workflows.

## Prerequisites

- AWS CLI v2 authenticated for the target account.
- Docker (buildx capable of linux/amd64).
- Terraform ≥ 1.5.
- A Route 53 hosted zone containing the `DOMAIN_NAME` you plan to use (ACM DNS validation requires this).

## Build and test locally

```sh
make ecr               # create ECR repo if missing
make build             # builds :latest and :<gitsha>
make docker-run        # serves the site on http://localhost:8080
```

Run a quick smoke test after `docker-run`:

```sh
curl -I http://localhost:8080
```

## Deploy with Terraform

Exports required for Route 53 + ACM:

```sh
export DOMAIN_NAME=site.example.com
export HOSTED_ZONE_ID=Z123456789
export ENV=dev
export AWS_REGION=us-east-1
```

Then:

```sh
make init
make plan
make deploy
```

Outputs include the ECR repository URI, ALB DNS name, and the Route 53 record created.

Destroy the stack with `make destroy`.

## CI workflow

`ci/github-actions.yml` assumes:

- OIDC role defined in `DEPLOY_ROLE_ARN` secret.
- `DOMAIN_NAME` and `HOSTED_ZONE_ID` secrets for Terraform.

The workflow builds/pushes the container image (tagged with the commit SHA), runs Terraform fmt/validate, and produces a plan in PRs.

## Verification checklist

- `docker run -p 8080:8080 <image>` then `curl localhost:8080` returns the hero page with cache headers.
- `terraform validate` and `terraform plan` succeed.
- After deployment, ALB HTTPS responds with 200s and target group stays healthy.

## Customize this stack

### Frontend content

- Replace `app/index.html` copy, imagery, and CTAs to match your brand.
- Extend `app/assets/styles.css` with your palette/type; keep the cache-busting headers in `nginx.conf` intact for best performance.
- If you add additional asset folders, copy them explicitly in `app/Dockerfile` (each `COPY --chown=nginx:nginx src dst` line is deliberate to avoid bloating images).

### Nginx behavior

- Update `app/nginx.conf` cache rules if you need bespoke TTLs; keep the `try_files` fallback so SPA routes continue to load.
- Listening on port 8080 is intentional to align with the ECS task definition—change both `container_port` in Terraform and the Nginx `listen` directives together if you deviate.

### Infrastructure parameters

- Tweak defaults in `terraform/variables.tf` (CPU, memory, desired count, health check path) and override via `make plan ENV=prod` etc.
- Provide `DOMAIN_NAME` and `HOSTED_ZONE_ID` environment variables before running Make targets so ACM DNS validation succeeds.
- Use unique `ENV` identifiers (e.g., `staging`, `prod`) to provision isolated stacks with names such as `portfolio-web-prod`.

## Operational guidelines

- Follow 2-space indentation across Terraform and shell snippets to match the repo style.
- Do **not** commit secrets or `.env` files—use AWS Secrets Manager/SSM if tasks need configuration.
- The ALB already redirects HTTP→HTTPS and uses `ELBSecurityPolicy-TLS13-1-2-2021-06`; adjust only if you have compliance requirements.
- IAM roles are scoped to the ECS tasks’ needs (execution role + optional task role). Add permissions there rather than broadening service roles.
- Configure Route 53 DNS and ACM certificates in the same region as your ALB for smoother validation.
