# A small vision model on your own machine

    sh demo.sh

It builds an image with two MobileNetV2 models (Apache-2.0, from the ONNX model zoo), then classifies
`macaw.jpg` with the network switched off: once with the full model, once with the 8-bit one. It needs
Docker only. The ONNX Runtime packages also exist for 64-bit ARM Linux.

`macaw.jpg` is "Ara macao 408004141" from Wikimedia Commons, published under CC0.
