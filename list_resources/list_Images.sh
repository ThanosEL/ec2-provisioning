#!/bin/bash

show_help() {
    cat << EOF
Usage: $0 <owner_id> <architecture>

Well Known Owner IDs
  099720109477   Canonical (Ubuntu) - official
  137112412989   Amazon (Amazon Linux)
  136693071363   Debian
  309956199498   Red Hat (RHEL)

Architecture (only one):
  amd64
  arm64

Example:
  $0 099720109477 amd64
EOF
}

if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    show_help
    exit 0
fi

if [[ $# -ne 2 ]]; then
    show_help
    exit 1
fi

owner_id="${1}"
arch="${2}"

if [[ "$arch" == "amd64" ]]; then
    aws_arch="x86_64"
else
    aws_arch="arm64"
fi

aws ec2 describe-images \
  --owners "$owner_id" \
  --filters \
    "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-*-${arch}-server-*" \
    "Name=state,Values=available" \
    "Name=architecture,Values=${aws_arch}" \
  --query 'sort_by(Images[?!contains(Name, `testing`) && !contains(Name, `daily`)], &CreationDate)[::-1].[ImageId,Name,Architecture,CreationDate]' \
  --output table \
  --region eu-west-1