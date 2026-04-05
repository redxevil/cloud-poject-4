## aws ecr create repository
aws ecr create-repository \
    --repository-name project-a/sample-repo \
    --image-tag-mutability IMMUTABLE


## aws codepipeline command \
aws codepipeline create-pipeline --cli-input-json file://MySecondPipeline.json
## aws ecs cluster create command
aws ecs create-cluster \
    --cluster-name MyCluster \
    --settings name=containerInsights,value=enhanced