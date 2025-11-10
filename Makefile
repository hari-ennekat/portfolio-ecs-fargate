SHELL := /bin/bash

AWS_REGION ?= us-east-1
ENV ?= dev
IMAGE_NAME ?= portfolio-web-$(ENV)
AWS_ACCOUNT_ID ?= $(shell aws sts get-caller-identity --query 'Account' --output text 2>/dev/null)
ECR_URI ?= $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com/$(IMAGE_NAME)
GIT_SHA ?= $(shell git rev-parse --short HEAD 2>/dev/null)
IMAGE_TAG ?= $(if $(GIT_SHA),$(GIT_SHA),latest)
TF := terraform -chdir=terraform

.PHONY: help ecr login build push clean init plan deploy destroy validate format check-domain docker-run

help:
	@echo "Usage:"
	@echo "  make ecr            - Ensure the ECR repository exists"
	@echo "  make build          - Build app Docker image (latest and git sha)"
	@echo "  make push           - Push both tags to ECR"
	@echo "  make plan           - Terraform plan (requires DOMAIN_NAME and HOSTED_ZONE_ID)"
	@echo "  make deploy         - Terraform apply"
	@echo "  make destroy        - Terraform destroy"
	@echo "  make docker-run     - Run container locally on :8080"

ecr:
	@test -n "$(AWS_ACCOUNT_ID)" || (echo "AWS credentials not configured"; exit 1)
	@aws ecr describe-repositories --repository-names $(IMAGE_NAME) --region $(AWS_REGION) >/dev/null 2>&1 || \
		aws ecr create-repository --repository-name $(IMAGE_NAME) --image-tag-mutability IMMUTABLE --region $(AWS_REGION)

login: ecr
	@aws ecr get-login-password --region $(AWS_REGION) | docker login --username AWS --password-stdin $(AWS_ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com

build:
	@test -n "$(AWS_ACCOUNT_ID)" || (echo "AWS credentials not configured"; exit 1)
	docker build --platform linux/amd64 -t $(ECR_URI):latest -t $(ECR_URI):$(IMAGE_TAG) app

push: login build
	docker push $(ECR_URI):$(IMAGE_TAG)
	docker push $(ECR_URI):latest

docker-run:
	docker run --rm -p 8080:8080 $(ECR_URI):$(IMAGE_TAG)

clean:
	docker rmi $(ECR_URI):$(IMAGE_TAG) $(ECR_URI):latest 2>/dev/null || true

init:
	$(TF) init

check-domain:
	@test -n "$(DOMAIN_NAME)" || (echo "DOMAIN_NAME env var required"; exit 1)
	@test -n "$(HOSTED_ZONE_ID)" || (echo "HOSTED_ZONE_ID env var required"; exit 1)

plan: init check-domain
	$(TF) fmt -recursive
	$(TF) plan -var="aws_region=$(AWS_REGION)" \
		-var="environment=$(ENV)" \
		-var="domain_name=$(DOMAIN_NAME)" \
		-var="hosted_zone_id=$(HOSTED_ZONE_ID)" \
		-var="image_tag=$(IMAGE_TAG)"

deploy: init check-domain
	$(TF) apply -auto-approve -var="aws_region=$(AWS_REGION)" \
		-var="environment=$(ENV)" \
		-var="domain_name=$(DOMAIN_NAME)" \
		-var="hosted_zone_id=$(HOSTED_ZONE_ID)" \
		-var="image_tag=$(IMAGE_TAG)"

destroy: init check-domain
	$(TF) destroy -auto-approve -var="aws_region=$(AWS_REGION)" \
		-var="environment=$(ENV)" \
		-var="domain_name=$(DOMAIN_NAME)" \
		-var="hosted_zone_id=$(HOSTED_ZONE_ID)" \
		-var="image_tag=$(IMAGE_TAG)"

validate: init
	$(TF) validate

format:
	$(TF) fmt -recursive
