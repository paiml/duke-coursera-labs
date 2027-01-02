# A container service: from your machine to Amazon ECS Express Mode

`demo.sh` builds the image, runs it, calls it, reads its log, ships version 2 and removes it. Then it prints
the fields of the ECS Express Mode request. It needs Docker, `curl` and `jq`; no AWS account.

    sh demo.sh

`express.sh` does the same five steps on AWS (create, show, logs, update, delete) and `deploy.yml` deploys on
each push. Both need an AWS account and are **not run by the tests**. The image has to be in a registry first,
for example Amazon ECR, and the two IAM roles named in `express.sh` have to exist. Delete the service when
you are done: the load balancer and the running tasks cost money.
