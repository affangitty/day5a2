terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Partial backend config: bucket / key / region are passed at
  # `terraform init -backend-config=...` time, so the SAME code keeps a
  # SEPARATE state file per environment (dev / stage / prod).
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "terraform"
    }
  }
}

locals {
  # Every resource name ends with the environment, e.g. affan-cicd-vpc-dev
  name_prefix = var.project
  suffix      = var.environment

  # Non-overlapping CIDRs per environment (so they could be peered later)
  vpc_cidrs = {
    dev   = "10.20.0.0/16"
    stage = "10.21.0.0/16"
    prod  = "10.22.0.0/16"
  }

  vpc_cidr    = local.vpc_cidrs[var.environment]
  subnet_cidr = cidrsubnet(local.vpc_cidr, 8, 1) # x.x.1.0/24
}

resource "aws_vpc" "training" {
  cidr_block           = local.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.name_prefix}-vpc-${local.suffix}"
  }
}

resource "aws_subnet" "training" {
  vpc_id                  = aws_vpc.training.id
  cidr_block              = local.subnet_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "${local.name_prefix}-subnet-${local.suffix}"
  }
}

resource "aws_security_group" "training" {
  name        = "${local.name_prefix}-sg-${local.suffix}"
  description = "CICD training security group (${var.environment})"
  vpc_id      = aws_vpc.training.id

  tags = {
    Name = "${local.name_prefix}-sg-${local.suffix}"
  }
}
