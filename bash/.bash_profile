# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/shad0t/.docker/bin"
# End of Docker Desktop section.

#!/bin/bash
# Source defaults if system is Linux-based
if [ -f "/etc/skel/.bashrc" ]; then
  source  /etc/skel/.bashrc
fi
# This breaks bash with a segfault in WSL2, it should propably not be here. Not the above code either, but since its
# holding up for now i'll keep it
#if [ -f "/etc/skel/.bash_profile" ]; then
  #echo "#TODO: Move sourcing-logic to correct runtime-stage"
  #source  /etc/skel/.bash_profile
#fi

#TODO: Add any local bins like
#/Users/shad0t/Library/Python/3.9/bin

## Variables ##
export TERM=xterm-256color
#export TERM=screen-256color
export SCREENDIR=~/.screen
export LC_ALL=en_US.UTF-8
export LANG=en_US.UTF-8
export CLICOLOR=1
#export LSCOLORS=GxFxCxDxBxegedabagaced

## Terminal behavior and environments ##
if [ -f "$HOME/.config/dotfiles/bash/bash-powerline/bash-powerline.sh" ]; then
  source $HOME/.config/dotfiles/bash/bash-powerline/bash-powerline.sh
fi
if [ -f "/opt/homebrew/opt/chruby/share/chruby/chruby.sh" ]; then
  source /opt/homebrew/opt/chruby/share/chruby/chruby.sh
  source /opt/homebrew/opt/chruby/share/chruby/auto.sh
  chruby ruby-3.4.7
fi

# The next few lines were added by Homebrew.. i just slightly modded them to not execute if it was nothing in those paths
# Setting PATH for Python 3.11
if [ -f "/Library/Frameworks/Python.framework/Versions/3.11/bin" ]; then
  PATH="/Library/Frameworks/Python.framework/Versions/3.11/bin:${PATH}"
  export PATH
fi
# Setting PATH for Python 3.14
if [ -f "/Library/Frameworks/Python.framework/Versions/3.14/bin" ]; then
  PATH="/Library/Frameworks/Python.framework/Versions/3.14/bin:${PATH}"
  export PATH
fi


