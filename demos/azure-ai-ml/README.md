# Azure Machine Learning: connect, read the data file, count it

    sh demo.sh

It installs the pinned packages in a container, makes a client from `config.json` (made-up ids; nothing is
sent), shows `data.yml`, downloads the public holidays dataset without an account and counts it. It needs
Docker and the network; no Azure account.
