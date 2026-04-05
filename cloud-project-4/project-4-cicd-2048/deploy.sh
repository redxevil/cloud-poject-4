#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INFRA_DIR="$ROOT_DIR/infrastructure"

# Shared deployment settings
AWS_REGION="${AWS_REGION:-ap-south-1}"
PROJECT_NAME="${PROJECT_NAME:-project-4-cicd-2048}"
ENVIRONMENT_NAME="${ENVIRONMENT_NAME:-dev}"

# ECR
REPOSITORY_NAME="${REPOSITORY_NAME:-p42048-game}"

# ECS cluster + networking
CLUSTER_NAME="${CLUSTER_NAME:-p42048-cluster}"
VPC_CIDR="${VPC_CIDR:-10.0.0.0/16}"
PUBLIC_SUBNET_1_CIDR="${PUBLIC_SUBNET_1_CIDR:-10.0.1.0/24}"
PUBLIC_SUBNET_2_CIDR="${PUBLIC_SUBNET_2_CIDR:-10.0.2.0/24}"
AVAILABILITY_ZONE_1="${AVAILABILITY_ZONE_1:-ap-south-1a}"
AVAILABILITY_ZONE_2="${AVAILABILITY_ZONE_2:-ap-south-1b}"

# IAM + artifacts
ARTIFACT_BUCKET_NAME="${ARTIFACT_BUCKET_NAME:-p42048-artifacts}"
CODEBUILD_SERVICE_ROLE_NAME="${CODEBUILD_SERVICE_ROLE_NAME:-p42048-codebuild-role}"
CODEPIPELINE_SERVICE_ROLE_NAME="${CODEPIPELINE_SERVICE_ROLE_NAME:-p42048-codepipeline-role}"
CODEDEPLOY_SERVICE_ROLE_NAME="${CODEDEPLOY_SERVICE_ROLE_NAME:-p42048-codedeploy-role}"
ECS_EXECUTION_ROLE_NAME="${ECS_EXECUTION_ROLE_NAME:-p42048-ecs-exec-role}"
ECS_TASK_ROLE_NAME="${ECS_TASK_ROLE_NAME:-p42048-ecs-task-role}"
GITHUB_CONNECTION_ARN="${GITHUB_CONNECTION_ARN:-arn:aws:codestar-connections:ap-south-1:123456789012:connection/replace-me}"

# ECS service + ALB
SERVICE_NAME="${SERVICE_NAME:-p42048-service}"
TASK_FAMILY="${TASK_FAMILY:-p42048-taskdef}"
CONTAINER_NAME="${CONTAINER_NAME:-p42048-container}"
CONTAINER_PORT="${CONTAINER_PORT:-80}"
DESIRED_COUNT="${DESIRED_COUNT:-1}"
TASK_CPU="${TASK_CPU:-256}"
TASK_MEMORY="${TASK_MEMORY:-512}"
LOG_GROUP_NAME="${LOG_GROUP_NAME:-/ecs/project-4-cicd-2048}"
BOOTSTRAP_IMAGE_URI="${BOOTSTRAP_IMAGE_URI:-public.ecr.aws/nginx/nginx:stable-alpine}"
ALB_NAME="${ALB_NAME:-p42048-alb}"
ALB_LISTENER_PORT="${ALB_LISTENER_PORT:-80}"
TEST_LISTENER_PORT="${TEST_LISTENER_PORT:-8080}"
TARGET_GROUP_BLUE_NAME="${TARGET_GROUP_BLUE_NAME:-p42048-blue}"
TARGET_GROUP_GREEN_NAME="${TARGET_GROUP_GREEN_NAME:-p42048-green}"
HEALTH_CHECK_PATH="${HEALTH_CHECK_PATH:-/}"
CODEDEPLOY_APPLICATION_NAME="${CODEDEPLOY_APPLICATION_NAME:-p42048-codedeploy-app}"
CODEDEPLOY_DEPLOYMENT_GROUP_NAME="${CODEDEPLOY_DEPLOYMENT_GROUP_NAME:-p42048-codedeploy-dg}"

# CodeBuild
CODEBUILD_PROJECT_NAME="${CODEBUILD_PROJECT_NAME:-p42048-build}"
BUILD_IMAGE="${BUILD_IMAGE:-aws/codebuild/standard:7.0}"
COMPUTE_TYPE="${COMPUTE_TYPE:-BUILD_GENERAL1_SMALL}"
IMAGE_TAG_FALLBACK="${IMAGE_TAG_FALLBACK:-latest}"

# CodePipeline
PIPELINE_NAME="${PIPELINE_NAME:-p42048-pipeline}"
GITHUB_OWNER="${GITHUB_OWNER:-your-github-username}"
GITHUB_REPO="${GITHUB_REPO:-2048-game}"
GITHUB_BRANCH="${GITHUB_BRANCH:-main}"

deploy_stack() {
  local stack_name="$1"
  local template_file="$2"
  shift 2

  echo ""
  echo "Deploying stack: $stack_name"
  aws cloudformation deploy \
    --region "$AWS_REGION" \
    --stack-name "$stack_name" \
    --template-file "$template_file" \
    --capabilities CAPABILITY_NAMED_IAM \
    --no-fail-on-empty-changeset \
    --parameter-overrides "$@"
}

deploy_stack \
  "${PROJECT_NAME}-ecr" \
  "$INFRA_DIR/ecr.yml" \
  "ProjectName=$PROJECT_NAME" \
  "RepositoryName=$REPOSITORY_NAME"

deploy_stack \
  "${PROJECT_NAME}-ecs-cluster" \
  "$INFRA_DIR/ecs-cluster.yml" \
  "ProjectName=$PROJECT_NAME" \
  "ClusterName=$CLUSTER_NAME" \
  "VpcCidr=$VPC_CIDR" \
  "PublicSubnet1Cidr=$PUBLIC_SUBNET_1_CIDR" \
  "PublicSubnet2Cidr=$PUBLIC_SUBNET_2_CIDR" \
  "AvailabilityZone1=$AVAILABILITY_ZONE_1" \
  "AvailabilityZone2=$AVAILABILITY_ZONE_2"

deploy_stack \
  "${PROJECT_NAME}-iam" \
  "$INFRA_DIR/iam.yml" \
  "ProjectName=$PROJECT_NAME" \
  "ArtifactBucketName=$ARTIFACT_BUCKET_NAME" \
  "CodeBuildServiceRoleName=$CODEBUILD_SERVICE_ROLE_NAME" \
  "CodePipelineServiceRoleName=$CODEPIPELINE_SERVICE_ROLE_NAME" \
  "CodeDeployServiceRoleName=$CODEDEPLOY_SERVICE_ROLE_NAME" \
  "ECSExecutionRoleName=$ECS_EXECUTION_ROLE_NAME" \
  "ECSTaskRoleName=$ECS_TASK_ROLE_NAME" \
  "GitHubConnectionArn=$GITHUB_CONNECTION_ARN"

deploy_stack \
  "${PROJECT_NAME}-ecs-service" \
  "$INFRA_DIR/ecs-service.yml" \
  "ProjectName=$PROJECT_NAME" \
  "EnvironmentName=$ENVIRONMENT_NAME" \
  "ServiceName=$SERVICE_NAME" \
  "TaskFamily=$TASK_FAMILY" \
  "ContainerName=$CONTAINER_NAME" \
  "ContainerPort=$CONTAINER_PORT" \
  "DesiredCount=$DESIRED_COUNT" \
  "TaskCpu=$TASK_CPU" \
  "TaskMemory=$TASK_MEMORY" \
  "LogGroupName=$LOG_GROUP_NAME" \
  "BootstrapImageUri=$BOOTSTRAP_IMAGE_URI" \
  "AlbName=$ALB_NAME" \
  "AlbListenerPort=$ALB_LISTENER_PORT" \
  "TestListenerPort=$TEST_LISTENER_PORT" \
  "TargetGroupBlueName=$TARGET_GROUP_BLUE_NAME" \
  "TargetGroupGreenName=$TARGET_GROUP_GREEN_NAME" \
  "HealthCheckPath=$HEALTH_CHECK_PATH" \
  "CodeDeployApplicationName=$CODEDEPLOY_APPLICATION_NAME" \
  "CodeDeployDeploymentGroupName=$CODEDEPLOY_DEPLOYMENT_GROUP_NAME"

deploy_stack \
  "${PROJECT_NAME}-codebuild" \
  "$INFRA_DIR/codebuild.yml" \
  "ProjectName=$PROJECT_NAME" \
  "CodeBuildProjectName=$CODEBUILD_PROJECT_NAME" \
  "BuildImage=$BUILD_IMAGE" \
  "ComputeType=$COMPUTE_TYPE" \
  "ImageTagFallback=$IMAGE_TAG_FALLBACK" \
  "TaskFamily=$TASK_FAMILY" \
  "ContainerName=$CONTAINER_NAME" \
  "ContainerPort=$CONTAINER_PORT" \
  "TaskCpu=$TASK_CPU" \
  "TaskMemory=$TASK_MEMORY" \
  "LogGroupName=$LOG_GROUP_NAME"

deploy_stack \
  "${PROJECT_NAME}-codepipeline" \
  "$INFRA_DIR/codepipeline.yml" \
  "ProjectName=$PROJECT_NAME" \
  "PipelineName=$PIPELINE_NAME" \
  "ArtifactBucketName=$ARTIFACT_BUCKET_NAME" \
  "GitHubOwner=$GITHUB_OWNER" \
  "GitHubRepo=$GITHUB_REPO" \
  "GitHubBranch=$GITHUB_BRANCH" \
  "GitHubConnectionArn=$GITHUB_CONNECTION_ARN"

echo ""
echo "Deployment flow completed."
