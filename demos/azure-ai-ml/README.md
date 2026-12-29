# Azure Machine Learning: the client, the data and the job, without an account

    sh demo.sh

It installs the pinned packages in a container, makes a client from `config.json` (made-up ids; nothing is
sent), shows `data.yml`, downloads the public holidays dataset without an account and counts it. Then it checks
the job and data files, builds the same job in Python and tries the old open datasets package. `submit.py`
needs a workspace and is only compiled. It needs Docker and the network; no Azure account.
