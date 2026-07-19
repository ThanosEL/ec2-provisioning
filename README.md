# aws-ec2-toolkit

Small Go + Bash toolkit for provisioning and managing EC2 instances via the AWS SDK.

## What it does

- **`main.go`** — Provisions an EC2 instance: creates/reuses a key pair, finds the latest official Ubuntu AMI, and launches the instance.
- **`list_resources/list_Images.sh`** — Lists official Ubuntu AMIs (base server, non-testing) for a given owner ID, sorted by creation date.
- **`list_resources/list_instance_types.sh`** — Lists EC2 instance types with vCPU, RAM, architecture, and free-tier eligibility.
- **`list_resources/list_snapshots.sh`** — Lists EBS snapshots with their source volume, attached instance, and creation date.

## Requirements

- Go 1.21+
- AWS CLI, configured with valid credentials (`aws configure`)
- An AWS account with EC2 permissions

## Usage

```bash
# Provision an instance
go run main.go

# List Ubuntu AMIs
./list_resources/list_Images.sh 099720109477

# List instance types
./list_resources/list_instance_types.sh t3

# List snapshots
./list_resources/list_snapshots.sh
```

## Notes

- Default region: `eu-west-1`
- Backups are managed via [Amazon Data Lifecycle Manager](https://docs.aws.amazon.com/ebs/latest/userguide/snapshot-ami-policy.html), tag-based (`backup: daily`)
