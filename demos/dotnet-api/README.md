# A C# service on .NET 10, in a container

    sh demo.sh

It builds the image in two stages, runs it, calls `/hello/Bob` and prints the log. It needs Docker and
`curl`; no .NET on your machine and no account. The same image deploys with `../ecs-express/express.sh`.
