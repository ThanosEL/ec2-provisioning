package main

import (
	"context"
	"fmt"
	"os"
	"sort"
	"strings"

	"github.com/aws/aws-sdk-go-v2/aws"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/ec2"
	"github.com/aws/aws-sdk-go-v2/service/ec2/types"
)

func main() {
	ctx := context.Background()
	instanceId, err := createEC2(ctx, "eu-west-1")
	if err != nil {
		fmt.Printf("createEC2 error: %s\n", err)
		os.Exit(1)
	}
	fmt.Printf("Instance id: %s\n", instanceId)
}

func createEC2(ctx context.Context, region string) (string, error) {
	cfg, err := config.LoadDefaultConfig(ctx, config.WithRegion(region))
	if err != nil {
		return "", fmt.Errorf("unable to load SDK config, %v", err)
	}

	ec2Client := ec2.NewFromConfig(cfg)

	var keyPairExists bool
	_, err = ec2Client.DescribeKeyPairs(ctx, &ec2.DescribeKeyPairsInput{
		KeyNames: []string{"athakats-key-2"},
	})
	if err != nil {
		if !strings.Contains(err.Error(), "InvalidKeyPair.NotFound") {
			return "", fmt.Errorf("DescribeKeyPairs error: %s", err)
		}
	} else {
		keyPairExists = true
	}

	if !keyPairExists {
		keyPair, err := ec2Client.CreateKeyPair(ctx, &ec2.CreateKeyPairInput{
			KeyName: aws.String("athakats-key-2"),
		})
		if err != nil {
			return "", fmt.Errorf("CreateKeyPair error: %s", err)
		}
		if err := os.WriteFile("aws-ec2.pem", []byte(*keyPair.KeyMaterial), 0600); err != nil {
			return "", fmt.Errorf("WriteFile error: %s", err)
		}
	}

	imageOutput, err := ec2Client.DescribeImages(ctx, &ec2.DescribeImagesInput{
		// https://documentation.ubuntu.com/aws/aws-how-to/instances/find-ubuntu-images/
		Owners: []string{"099720109477"},
		Filters: []types.Filter{
			{
				Name:   aws.String("name"),
				Values: []string{"ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-amd64-server-*"},
			},
			{
				Name:   aws.String("virtualization-type"),
				Values: []string{"hvm"},
			},
			{
				Name:   aws.String("state"),
				Values: []string{"available"},
			},
		},
	})
	if err != nil {
		return "", fmt.Errorf("DescribeImages error: %s", err)
	}
	if len(imageOutput.Images) == 0 {
		return "", fmt.Errorf("imageOutput.Images has 0 length")
	}

	sort.Slice(imageOutput.Images, func(i, j int) bool {
		return *imageOutput.Images[i].CreationDate > *imageOutput.Images[j].CreationDate
	})

	instance, err := ec2Client.RunInstances(ctx, &ec2.RunInstancesInput{
		// list images with list_Images.sh
		ImageId:  imageOutput.Images[0].ImageId,
		KeyName:  aws.String("athakats-key-2"),
		MinCount: aws.Int32(1),
		MaxCount: aws.Int32(1),
		// Run list_instance_types.sh for more info
		InstanceType: types.InstanceTypeT3Micro,
		// Give a name for your EC2
		TagSpecifications: []types.TagSpecification{
			{
				ResourceType: types.ResourceTypeInstance,
				Tags: []types.Tag{
					{
						Key:   aws.String("Name"),
						Value: aws.String("ec2-1"),
					},
				},
			},
		},
	})
	if err != nil {
		return "", fmt.Errorf("RunInstances error: %s", err)
	}

	if len(instance.Instances) == 0 {
		return "", fmt.Errorf("instance.Instances has 0 length")
	}

	return *instance.Instances[0].InstanceId, nil
}
