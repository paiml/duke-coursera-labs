# SSH: a key, a connection, a file

    sh demo.sh

Two containers play a laptop and a server. The demo makes a key pair, carries the public half to the server
through a shared folder and makes it the server's `authorized_keys` (a cloud provider does this for you),
runs commands there, copies a file, shows what SSH does when the private key can be read by others, and
repairs it. It needs Docker only; no cloud account.
