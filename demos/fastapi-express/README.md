# A FastAPI service: tested, containerized, and deployed by GitHub Actions

`demo.sh` runs the tests, then runs an image whose Dockerfile forgot the stop word list, reads the
error from the log, and runs the repaired image. `deploy.yml` is the workflow that deploys to Amazon
ECS Express Mode (see also `../ecs-express`); it needs an AWS account and is not run by the tests.

    sh demo.sh
