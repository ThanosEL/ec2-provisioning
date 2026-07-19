# #!/bin/bash

# region="eu-west-1"

# aws ec2 describe-snapshots \
#   --owner-ids self \
#   --region "$region" \
#   --query 'sort_by(Snapshots, &StartTime)[::-1].[SnapshotId,VolumeId,StartTime]' \
#   --output text | while read -r snapshot_id volume_id start_time; do

#     # Find instance_id from volume_id
#     instance_id=$(aws ec2 describe-volumes \
#       --volume-ids "$volume_id" \
#       --region "$region" \
#       --query 'Volumes[0].Attachments[0].InstanceId' \
#       --output text)

#     # Find Name tag of instance
#     instance_name=$(aws ec2 describe-instances \
#       --instance-ids "$instance_id" \
#       --region "$region" \
#       --query 'Reservations[0].Instances[0].Tags[?Key==`Name`].Value | [0]' \
#       --output text)

#     echo "Snapshot: $snapshot_id | Volume: $volume_id | Instance: $instance_id ($instance_name) | Date: $start_time"
# done

# =================================================================================================================================================

#!/bin/bash

region="eu-west-1"

# 1 call: all snapshots
snapshots=$(aws ec2 describe-snapshots \
  --owner-ids self \
  --region "$region" \
  --query 'sort_by(Snapshots, &StartTime)[::-1].[SnapshotId,VolumeId,StartTime]' \
  --output text)

# 1 call: all volumes → volume_id : instance_id mapping
volume_map=$(aws ec2 describe-volumes \
  --region "$region" \
  --query 'Volumes[].[VolumeId,Attachments[0].InstanceId]' \
  --output text)

# 1 call: all instances → instance_id : name mapping
instance_map=$(aws ec2 describe-instances \
  --region "$region" \
  --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`].Value|[0]]' \
  --output text)

# Make matching localy, without new API calls
echo "$snapshots" | while read -r snapshot_id volume_id start_time; do
    instance_id=$(echo "$volume_map" | awk -v vol="$volume_id" '$1==vol {print $2}')
    instance_name=$(echo "$instance_map" | awk -v inst="$instance_id" '$1==inst {print $2}')
    echo "Snapshot: $snapshot_id | Volume: $volume_id | Instance: $instance_id ($instance_name) | Date: $start_time"
done