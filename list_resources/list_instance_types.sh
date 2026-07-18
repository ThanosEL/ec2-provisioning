#!/bin/bash

show_help() {
    cat << EOF
Usage: $0 [family_prefix]


All  t3, t4g):
  $0 t3
  $0 t4g

No argument, shows all free-tier eligible types (some are: some free tier usage)

Options:
  -h, --help
EOF
}

if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    show_help
    exit 0
fi

region="eu-west-1"

if [[ -z "$1" ]]; then
    # No argument: free-tier eligible types
    aws ec2 describe-instance-types \
      --filters "Name=free-tier-eligible,Values=true" \
      --query 'InstanceTypes[].[InstanceType,VCpuInfo.DefaultVCpus,MemoryInfo.SizeInMiB,ProcessorInfo.SupportedArchitectures[0],NetworkInfo.NetworkPerformance]' \
      --output table \
      --region "$region"
else
    family="$1"
    aws ec2 describe-instance-types \
      --filters "Name=instance-type,Values=${family}.*" \
      --query 'InstanceTypes[].[InstanceType,VCpuInfo.DefaultVCpus,MemoryInfo.SizeInMiB,ProcessorInfo.SupportedArchitectures[0],NetworkInfo.NetworkPerformance]' \
      --output table \
      --region "$region"
fi