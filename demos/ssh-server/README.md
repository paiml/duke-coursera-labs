# SSH: a key, a connection, a file

    sh demo.sh

Two containers play a laptop and a server. As the user `learner` on the laptop, the demo makes a key pair, sends
the public half to the server with `ssh-copy-id`, runs commands there, copies a file, shows what SSH does when the
private key can be read by others, and repairs it. It needs Docker only; no cloud account.

`ssh-copy-id` needs one login before the key is in place. The server account has a throwaway password for that,
`demo-only`, set when the image is built; a helper named in `SSH_ASKPASS` answers the question, so nothing is
typed. On your own server, type your password when you are asked.

`PasswordAuthentication no` in `~/.ssh/config` is a setting of your own client: it then logs in with keys only.
The server still accepts passwords until its own settings say otherwise.
