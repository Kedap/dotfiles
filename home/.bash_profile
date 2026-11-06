# .bash_profile

# Get the aliases and functions
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

# User specific environment and startup programs

if [ -e /home/d4n/.nix-profile/etc/profile.d/nix.sh ]; then . /home/d4n/.nix-profile/etc/profile.d/nix.sh; fi # added by Nix installer
. "$HOME/.cargo/env"


# Added by Antigravity CLI installer
export PATH="/home/d4n/.local/bin:$PATH"
