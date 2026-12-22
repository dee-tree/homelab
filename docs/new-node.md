# Adding new node

## Create a user

1. Instead using root user, create specific user:

```sh
sudo adduser <username> (debian)
sudo useradd <username> (arch)
```

2. Grant `sudo` access if user is admin:

```sh
sudo usermod -aG sudo <username>
```

3. Allow `sudo` without password:

```sh
sudo visudo -f /etc/sudoers.d/<username>
# add:
<username> ALL=(ALL) NOPASSWD: ALL

sudo chmod 0440 /etc/sudoers.d/<username>
sudo visudo -c # syntax check
```

## Install ssh key

```sh
ssh-copy-id -i <path-to-ssh-public-key> <username>@<hostname> -p <port>
```

## Change ssh port

```sh
sudo nvim /etc/ssh/sshd_config
# Find and change Port=<port> definition
```

> [!WARNING]
> Don't forget to open a port for firewall!

```sh
sudo ufw status
sudo ufw allow <port>/tcp
```

For ubuntu, to apply port change, it's required to:
```sh
sudo systemctl daemon-reload
sudo systemctl restart ssh.socket
sudo systemctl restart ssh
```

## Disable root login

> [!WARNING]
> Ensure admin user authentication works before disabling root login.

```sh
sudo nvim /etc/ssh/sshd_config

# Set explicitly:
PermitRootLogin no
AllowUsers <specify users>
```

## Change hostname

```sh
sudo hostnamectl set-hostname <hostname>
# also update:
sudo nvim /etc/hosts
```

-----

## Add ghostty terminfo (if ghosty terminal is used):

```sh
# for a user from remote host:
infocmp -x xterm-ghostty | ssh <node> -p <port> 'mkdir -p ~/.terminfo && tic -x -o ~/.terminfo -'

infocmp -x xterm-ghostty | ssh <node> -p <port> 'cat > /tmp/xterm-ghostty.terminfo'

# at host itself:
sudo tic -x -o /usr/share/terminfo /tmp/xterm-ghostty.terminfo
```

## Install nix

```sh
curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install | sh -s -- --daemon
```

Add flakes support:

```sh
# Put:
experimental-features = nix-command flakes
# into:
~/.config/nix/nix.conf
```

## Install home-manager

```sh
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
nix-channel --update
nix-shell '<home-manager>' -A install
```

And activate it:
```sh
home-manager switch --flake </path/to/flake/dir>#<username>@<host>
# host or both host and username could be omitted if matched with system
```
