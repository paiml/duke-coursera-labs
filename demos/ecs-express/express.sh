#!/bin/sh
# One container image on Amazon ECS Express Mode: create, show, logs, new version, delete.
# It needs an AWS account, and the service costs money while it runs. demo.sh does not run this file.
set -eu
usage='usage: express.sh create IMAGE PORT | show ARN | logs ARN | update ARN IMAGE PORT | delete ARN'

role() {
  account="$(aws sts get-caller-identity --query Account --output text)"
  printf 'arn:aws:iam::%s:role/%s' "${account}" "$1"
}

container() {
  cat <<EOF
{"image": "$1", "containerPort": $2}
EOF
}

case "${1:-}" in
  create)
    aws ecs create-express-gateway-service \
      --service-name "${SERVICE:-express-hello}" \
      --primary-container "$(container "${2:?image}" "${3:?port}")" \
      --execution-role-arn "$(role ecsTaskExecutionRole)" \
      --infrastructure-role-arn "$(role ecsInfrastructureRoleForExpressServices)" \
      --health-check-path "${HEALTH:-/}" \
      --monitor-resources
    ;;
  show)
    aws ecs describe-express-gateway-service --service-arn "${2:?arn}"
    ;;
  logs)
    group="$(aws ecs describe-express-gateway-service --service-arn "${2:?arn}" \
      --query 'service.activeConfigurations[0].primaryContainer.awsLogsConfiguration.logGroup' \
      --output text)"
    aws logs tail "${group}" --since 10m
    ;;
  update)
    aws ecs update-express-gateway-service --service-arn "${2:?arn}" \
      --primary-container "$(container "${3:?image}" "${4:?port}")" \
      --monitor-resources
    ;;
  delete)
    aws ecs delete-express-gateway-service --service-arn "${2:?arn}" --monitor-resources
    ;;
  *)
    echo "${usage}" >&2
    exit 2
    ;;
esac
