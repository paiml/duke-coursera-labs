# SSH: a key, a connection, a file

    sh demo.sh

Two containers play a laptop and a server. The demo makes a key pair, gives the server the public half,
runs commands there, copies a file, shows what SSH does when the private key can be read by others, and
repairs it. It needs Docker only; no cloud account.
