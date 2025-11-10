# Repository Guidelines — ECS (Fargate)

## Project Structure
- `app/` static site served by Nginx (Dockerfile).
- `terraform/` ECR repo, ECS cluster/service (Fargate), ALB, ACM, Route 53.
- `ci/` optional build pipeline configs.
- `Makefile` ecr/build/push/plan/deploy/destroy.

## Build, Test, Run
- Build: `make ecr && make build` (tags image `:latest` and `:<gitsha>`).
- Push: `make push` to ECR.
- Infra: `make init && make plan ENV=dev && make deploy ENV=dev`.
- Verify: open ALB/HTTPS URL, check Nginx serves portfolio.

## Style & Naming
- 2‑space indentation; no tabs.
- Docker: small images (alpine), multi‑stage if needed, non‑root user.
- Terraform: `terraform fmt -recursive`; names `portfolio-web-<env>`.
- Nginx: cache static assets; serve `index.html` as default.

## Testing
- Container: `docker run -p 8080:80 <image>` then `curl localhost:8080`.
- Infra: `terraform validate`; confirm target group health checks.
- Manual: HTTPS via ALB; content cached; zero 5xx in CloudWatch.

## Commits & PRs
- Prefix: `app:`, `docker:`, `terraform:`, `ci:`.
- Include image tag, ECR repo, and plan deltas in PR description.
- Screenshots: ALB listener, healthy targets, site render.

## Security & Privacy
- HTTPS via ACM on ALB; redirect HTTP→HTTPS.
- Tasks run with least‑privilege IAM; no host access.
- Secrets via SSM/Secrets Manager env vars (no `.env` in repo).
- No personal data storage; serve static assets only.

## Notes
- Scale via ECS service desired count or autoscaling policy.
- Use `ghcr.io` or ECR; keep retention policy for old images.

## Widely Used Solutions & References
- AWS Copilot CLI + Fargate portfolio samples are battle-tested; align Dockerfile/manifest to stay compatible.
- The AWS "ECS Fargate Reference Architecture" (ALB + HTTPS + CI/CD) is the dominant pattern for containerized marketing sites—reuse its logging/observability modules.
- Many agencies run Nginx static sites on Fargate using GitHub Actions → ECR → ECS blue/green deployments; hook into that workflow via `ci/` configs.
- Consider AWS Sample repos (`aws-containers/amazon-ecs-fargate-cdk`, `aws-samples/ecs-refarch-continuous-deployment`) when extending autoscaling, canary, or WAF support.
