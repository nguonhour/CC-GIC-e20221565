#!/usr/bin/env bash
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_PAGER=""
stack=lab9-ecs-e20221565
if [[ ${1:-} == cleanup ]]; then
  aws cloudformation delete-stack --stack-name "$stack"
  aws cloudformation wait stack-delete-complete --stack-name "$stack"
  echo "Lab 9 stack deleted."
  exit
fi
aws sts get-caller-identity
vpc=$(aws ec2 describe-vpcs --filters Name=is-default,Values=true --query 'Vpcs[0].VpcId' --output text)
subnet() {
  aws ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" "Name=availability-zone,Values=$1" Name=default-for-az,Values=true --query 'Subnets[0].SubnetId' --output text
}
a=$(subnet us-east-1a)
b=$(subnet us-east-1b)
[[ $vpc == vpc-* && $a == subnet-* && $b == subnet-* ]] || { echo "Default VPC or required subnets missing."; exit 1; }
template=$(mktemp)
trap 'rm -f "$template"' EXIT
cat > "$template" <<'TEMPLATE'
{
  "Parameters": {
    "Vpc": {
      "Type": "String"
    },
    "SubnetA": {
      "Type": "String"
    },
    "SubnetB": {
      "Type": "String"
    },
    "DeployService": {
      "Type": "String"
    },
    "Ami": {
      "Type": "AWS::SSM::Parameter::Value<AWS::EC2::Image::Id>",
      "Default": "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
    }
  },
  "Conditions": {
    "ImageReady": {
      "Fn::Equals": [
        {
          "Ref": "DeployService"
        },
        "yes"
      ]
    }
  },
  "Resources": {
    "Repo": {
      "Type": "AWS::ECR::Repository",
      "Properties": {
        "RepositoryName": "ecs-container-repo",
        "EmptyOnDelete": true
      }
    },
    "BuilderGroup": {
      "Type": "AWS::EC2::SecurityGroup",
      "Properties": {
        "GroupDescription": "Lab 9 image builder",
        "VpcId": {
          "Ref": "Vpc"
        }
      }
    },
    "Builder": {
      "Type": "AWS::EC2::Instance",
      "Properties": {
        "InstanceType": "t2.micro",
        "ImageId": {
          "Ref": "Ami"
        },
        "IamInstanceProfile": "LabInstanceProfile",
        "NetworkInterfaces": [
          {
            "DeviceIndex": "0",
            "AssociatePublicIpAddress": true,
            "SubnetId": {
              "Ref": "SubnetA"
            },
            "GroupSet": [
              {
                "Fn::GetAtt": [
                  "BuilderGroup",
                  "GroupId"
                ]
              }
            ]
          }
        ],
        "Tags": [
          {
            "Key": "Name",
            "Value": "ecs-instance"
          }
        ],
        "UserData": {
          "Fn::Base64": {
            "Fn::Sub": "#!/bin/bash\nset -euxo pipefail\ndnf install -y docker\nsystemctl enable --now docker\nmkdir -p /opt/ecs-demo\ncd /opt/ecs-demo\nbase64 -d > Dockerfile <<'FILE'\nRlJPTSBweXRob246My45LXNsaW0KV09SS0RJUiAvYXBwCkNPUFkgLiAuClJVTiBwaXAgaW5zdGFsbCBmbGFzayByZXF1ZXN0cwpFWFBPU0UgNTAwMApDTUQgWyJweXRob24iLCAiYXBwLnB5Il0K\nFILE\nbase64 -d > app.py <<'FILE'\nZnJvbSBmbGFzayBpbXBvcnQgRmxhc2sKaW1wb3J0IHJlcXVlc3RzCmltcG9ydCBvcwoKYXBwID0gRmxhc2soX19uYW1lX18pCgpkZWYgZ2V0X2F6KCk6CiAgICAjIEVDUyBUYXNrIE1ldGFkYXRhIFVSSSBpcyBhdXRvbWF0aWNhbGx5IHByb3ZpZGVkIGJ5IEFXUyBpbiB0aGUgY29udGFpbmVyCiAgICBtZXRhZGF0YV91cmwgPSBvcy5lbnZpcm9uLmdldCgnRUNTX0NPTlRBSU5FUl9NRVRBREFUQV9VUklfVjQnKQogICAgaWYgbWV0YWRhdGFfdXJsOgogICAgICAgIHRyeToKICAgICAgICAgICAgIyBRdWVyeSB0aGUgdGFzayBtZXRhZGF0YSBlbmRwb2ludAogICAgICAgICAgICByZXNwb25zZSA9IHJlcXVlc3RzLmdldChmInttZXRhZGF0YV91cmx9L3Rhc2siKQogICAgICAgICAgICBkYXRhID0gcmVzcG9uc2UuanNvbigpCiAgICAgICAgICAgIHJldHVybiBkYXRhLmdldCgnQXZhaWxhYmlsaXR5Wm9uZScsICdVbmtub3duIEFaJykKICAgICAgICBleGNlcHQgRXhjZXB0aW9uIGFzIGU6CiAgICAgICAgICAgIHJldHVybiBmIkVycm9yIGZldGNoaW5nIEFaOiB7c3RyKGUpfSIKICAgIHJldHVybiAiTm90IHJ1bm5pbmcgaW4gRUNTIChMb2NhbC9DbG91ZDkpIgoKQGFwcC5yb3V0ZSgnLycpCmRlZiBoZWxsbygpOgogICAgYXogPSBnZXRfYXooKQogICAgcmV0dXJuIGYiIiIKICAgIDxoMT5IZWxsbyBmcm9tIEVDUyBEZW1vIEFwcCE8L2gxPgogICAgPHA+PGI+Q3VycmVudCBBdmFpbGFiaWxpdHkgWm9uZTo8L2I+IHthen08L3A+CiAgICA8cD5SZWZyZXNoIHRoZSBwYWdlIHRvIHNlZSBpZiB0aGUgTG9hZCBCYWxhbmNlciBzd2l0Y2hlcyB5b3UgdG8gYW5vdGhlciB6b25lITwvcD4KICAgICIiIgoKaWYgX19uYW1lX18gPT0gJ19fbWFpbl9fJzoKICAgIGFwcC5ydW4oaG9zdD0nMC4wLjAuMCcsIHBvcnQ9NTAwMCkK\nFILE\nREGISTRY=${AWS::AccountId}.dkr.ecr.us-east-1.amazonaws.com\naws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin \"$REGISTRY\"\ndocker build -t \"$REGISTRY/${Repo}:latest\" .\ndocker push \"$REGISTRY/${Repo}:latest\"\n"
          }
        }
      }
    },
    "AlbGroup": {
      "Type": "AWS::EC2::SecurityGroup",
      "Properties": {
        "GroupName": "alb-sg",
        "GroupDescription": "HTTP to lab load balancer",
        "VpcId": {
          "Ref": "Vpc"
        },
        "SecurityGroupIngress": [
          {
            "IpProtocol": "tcp",
            "FromPort": 80,
            "ToPort": 80,
            "CidrIp": "0.0.0.0/0"
          }
        ]
      }
    },
    "TaskGroup": {
      "Type": "AWS::EC2::SecurityGroup",
      "Properties": {
        "GroupName": "ecs-task-sg",
        "GroupDescription": "Application traffic from lab load balancer",
        "VpcId": {
          "Ref": "Vpc"
        },
        "SecurityGroupIngress": [
          {
            "IpProtocol": "tcp",
            "FromPort": 5000,
            "ToPort": 5000,
            "SourceSecurityGroupId": {
              "Fn::GetAtt": [
                "AlbGroup",
                "GroupId"
              ]
            }
          }
        ]
      }
    },
    "Alb": {
      "Type": "AWS::ElasticLoadBalancingV2::LoadBalancer",
      "Properties": {
        "Name": "ecs-demo-alb",
        "Scheme": "internet-facing",
        "Type": "application",
        "Subnets": [
          {
            "Ref": "SubnetA"
          },
          {
            "Ref": "SubnetB"
          }
        ],
        "SecurityGroups": [
          {
            "Fn::GetAtt": [
              "AlbGroup",
              "GroupId"
            ]
          }
        ]
      }
    },
    "Targets": {
      "Type": "AWS::ElasticLoadBalancingV2::TargetGroup",
      "Properties": {
        "Name": "ecs-target-group",
        "Protocol": "HTTP",
        "Port": 5000,
        "TargetType": "ip",
        "HealthCheckPath": "/",
        "VpcId": {
          "Ref": "Vpc"
        }
      }
    },
    "Listener": {
      "Type": "AWS::ElasticLoadBalancingV2::Listener",
      "Properties": {
        "LoadBalancerArn": {
          "Ref": "Alb"
        },
        "Protocol": "HTTP",
        "Port": 80,
        "DefaultActions": [
          {
            "Type": "forward",
            "TargetGroupArn": {
              "Ref": "Targets"
            }
          }
        ]
      }
    },
    "Cluster": {
      "Type": "AWS::ECS::Cluster",
      "Properties": {
        "ClusterName": "ecs-demo-cluster"
      }
    },
    "Task": {
      "Type": "AWS::ECS::TaskDefinition",
      "Properties": {
        "Family": "ecs-demo-task",
        "Cpu": "512",
        "Memory": "1024",
        "NetworkMode": "awsvpc",
        "RequiresCompatibilities": [
          "FARGATE"
        ],
        "ExecutionRoleArn": {
          "Fn::Sub": "arn:aws:iam::${AWS::AccountId}:role/LabRole"
        },
        "TaskRoleArn": {
          "Fn::Sub": "arn:aws:iam::${AWS::AccountId}:role/LabRole"
        },
        "RuntimePlatform": {
          "CpuArchitecture": "X86_64",
          "OperatingSystemFamily": "LINUX"
        },
        "ContainerDefinitions": [
          {
            "Name": "ecs-demo-container",
            "Image": {
              "Fn::Sub": "${Repo.RepositoryUri}:latest"
            },
            "Essential": true,
            "PortMappings": [
              {
                "ContainerPort": 5000,
                "Protocol": "tcp"
              }
            ]
          }
        ]
      }
    },
    "Service": {
      "Type": "AWS::ECS::Service",
      "Properties": {
        "Cluster": {
          "Ref": "Cluster"
        },
        "ServiceName": "ecs-demo-service",
        "LaunchType": "FARGATE",
        "DesiredCount": 2,
        "TaskDefinition": {
          "Ref": "Task"
        },
        "NetworkConfiguration": {
          "AwsvpcConfiguration": {
            "AssignPublicIp": "ENABLED",
            "Subnets": [
              {
                "Ref": "SubnetA"
              },
              {
                "Ref": "SubnetB"
              }
            ],
            "SecurityGroups": [
              {
                "Fn::GetAtt": [
                  "TaskGroup",
                  "GroupId"
                ]
              }
            ]
          }
        },
        "LoadBalancers": [
          {
            "ContainerName": "ecs-demo-container",
            "ContainerPort": 5000,
            "TargetGroupArn": {
              "Ref": "Targets"
            }
          }
        ]
      },
      "DependsOn": "Listener",
      "Condition": "ImageReady"
    }
  },
  "Outputs": {
    "Dns": {
      "Value": {
        "Fn::GetAtt": [
          "Alb",
          "DNSName"
        ]
      }
    },
    "TargetGroup": {
      "Value": {
        "Ref": "Targets"
      }
    },
    "LoadBalancer": {
      "Value": {
        "Ref": "Alb"
      }
    }
  }
}
TEMPLATE
deploy() {
  aws cloudformation deploy --stack-name "$stack" --template-file "$template" --parameter-overrides "Vpc=$vpc" "SubnetA=$a" "SubnetB=$b" "DeployService=$1" --no-fail-on-empty-changeset
}
if ! aws cloudformation describe-stacks --stack-name "$stack" >/dev/null 2>&1; then deploy no; fi
for attempt in {1..60}; do
  if aws ecr describe-images --repository-name ecs-container-repo --image-ids imageTag=latest >/dev/null 2>&1; then break; fi
  if [[ $attempt == 60 ]]; then echo "Image push timed out. Check the builder cloud-init log or EC2 system log."; exit 1; fi
  sleep 10
done
deploy yes
output() {
  aws cloudformation describe-stacks --stack-name "$stack" --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue | [0]" --output text
}
aws ecs describe-services --cluster ecs-demo-cluster --services ecs-demo-service --query 'services[0].[desiredCount,runningCount]' --output table
aws elbv2 describe-target-health --target-group-arn "$(output TargetGroup)" --query 'TargetHealthDescriptions[].[Target.Id,Target.Port,TargetHealth.State]' --output table
echo "01-ecr-image.png https://us-east-1.console.aws.amazon.com/ecr/repositories/private/$(aws sts get-caller-identity --query Account --output text)/ecs-container-repo?region=us-east-1"
echo "02-target-health.png https://us-east-1.console.aws.amazon.com/ec2/home?region=us-east-1#TargetGroup:targetGroupArn=$(output TargetGroup)"
echo "03-ecs-service.png https://us-east-1.console.aws.amazon.com/ecs/v2/clusters/ecs-demo-cluster/services?region=us-east-1"
echo "04-load-balancer.png https://us-east-1.console.aws.amazon.com/ec2/home?region=us-east-1#LoadBalancer:loadBalancerArn=$(output LoadBalancer)"
echo "05-app-zone-a.png and 06-app-zone-b.png http://$(output Dns)"
echo "After saving all six screenshots, run: bash lab9-deploy.sh cleanup"
