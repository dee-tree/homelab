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

## Change root password

```sh
sudo passwd root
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

> [!NOTE]
> Firewall 'ufw' installation at ubuntu:
> ```sh
> sudo apt install ufw
> sudo ufw allow OpenSSH
> sudo ufw allow <custom_ssh_port>/tcp
> sudo ufw default deny incoming
> sudo ufw default allow outgoing
> sudo ufw enable
> ```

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

## Add system-manager configuration

1. add `config/hosts/<hostname>` configuration
2. for `<hostname>.wan`, check interfaces list with `ip -br addr`
3. add a node in `homelab.secrets`

For system-manager deploy, signed trusted key is required to be set on target host.

For the first deploy, on the target host:
```sh
echo 'require-sigs = false' | sudo tee -a /etc/nix/nix.conf
# or just add the signature directly:
echo 'extra-trusted-public-keys = nix.deploy.<host>:AAAA' | sudo tee -a /etc/nix/nix.conf
sudo systemctl restart nix-daemon
```
After it, remove `require-sigs` from the config.

See `nix.settings."extra-trusted-public-keys"` at `homelab/modules/core/default.nix` for pushable keys, and if you do deploy from non-known host, generate the key for it and populate to trusted public keys with:

```sh
# at deploy machine
nix key generate-secret --key-name nix.deploy.<host> > ~/.nix.deploy.<host>.sk
# and add the public key to trusted keys at the core.nix:
nix key convert-secret-to-public < ~/.nix.deploy.<host>.sk
```

Do it manually with `/etc/nix/nix.conf`.

## Set fish as a default shell

```sh
which fish # ensure fish is installed
which fish | sudo tee -a /etc/shells
chsh -s $(which fish)
```
