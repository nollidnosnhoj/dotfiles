if status is-login; or status is-interactive
    if test -x /usr/bin/wsl2-ssh-agent
        /usr/bin/wsl2-ssh-agent -format fish | source
    end
end
