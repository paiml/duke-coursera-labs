# A FastAPI service: build, ship, change one line, ship again

`sh demo.sh` runs the test, builds the image, pushes it to a registry on your own machine, runs what the registry
holds, changes one line and ships version 2. Needs Docker and `curl`; no account.

On AWS, the registry is Amazon ECR and the service is Amazon ECS Express Mode: push the image there, then
`sh ../ecs-express/express.sh create IMAGE 8080`, and `update ARN IMAGE 8080` for a new version. That needs an
account, costs money while the service runs, and is not run by the tests.

A `Makefile` holds the install, lint and test steps; `.github/workflows/ci.yml` runs the same steps on every push.
