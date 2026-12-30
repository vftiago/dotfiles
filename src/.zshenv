# Herdr's terminals lose the variables wsl.exe sets; VS Code's `code` needs this one.
[ -n "$HC_TERMINAL_ID" ] && [ -z "$WSL_DISTRO_NAME" ] && export WSL_DISTRO_NAME=Ubuntu-20.04
