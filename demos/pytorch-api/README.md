# A PyTorch model behind FastAPI, in a container

    sh demo.sh

It builds the image (the model is put inside), runs it, sends `cat.jpg` to `/predict` and prints the log.
It needs Docker and `curl`; no account and no GPU. The same image deploys with `../ecs-express/express.sh`.

`cat.jpg` is "Red tabby staring at the camera" from Wikimedia Commons, published under CC0.
