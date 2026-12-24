if [[ -s "/etc/skel/.bashrc" ]]; then
    source "etc/skel/.bashrc"
fi

if ! [[ ${PATH} =~ "${HOME}/.local/bin" ]]; then
    export PATH="${HOME}/.local/bin:${PATH}"
fi

if [[ -f "${HOME}/.local/bin/asdf" ]]; then
    export PATH="${ASDF_DATA_DIR:-${HOME}/.asdf}/shims:${PATH}"
    . <(asdf completion bash)
fi

if ( command -v fortune &> /dev/null ) && [ -d "${HOME}/.config/fortunes" ]
then
    printf "\n"
    fortune ${HOME}/.config/fortunes
    printf "\n"
fi


# Reference: https://www.jwillikers.com/backup-and-restore-a-gpg-key
alias backup-gpg='gpg -o private.gpg --export-options backup --export-secret-keys'
alias restore-gpg='gpg --import-options restore --import'


if [[ -s "${HOME}/.bashrc.local" ]]; then
    source ${HOME}/.bashrc.local
fi


# Local Variables:
# mode: sh
# End:
