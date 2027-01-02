# A model as a container service

`sh demo.sh` builds the image (the model is trained inside the build), asks the running container for three
predictions, pushes the image to a registry on your own machine and runs what the registry holds.
Needs Docker and `curl`; no account.

On AWS the registry is Amazon ECR and the service is Amazon ECS Express Mode:
`sh ../ecs-express/express.sh create IMAGE 8080`, with `HEALTH=/docs`. That needs an account, costs money
while the service runs, and is not run by the tests.
