# Source: https://stackoverflow.com/a/18915067
SSH_ENV="$HOME/.ssh/environment"
SSH_AUTH_SOCK="$HOME/.ssh/ssh-auth-sock"

# This beautiful (long) UNIX command finds all sockets open to SSH agents.
# This helps us find any zombified ssh-agents that may be messing with our system.
function find_ssh_agents() {
    local folder
    if [[ "$OSTYPE" == "darwin"* ]]; then
        folder="/var/"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        folder="/tmp/"
    fi

    socketPath=`find $folder -type s -user $(whoami) -ls 2>/dev/null | grep -E '/ssh-\w+/' | sort --key 8M --key 9n | rev | cut -d ' ' -f 1 | rev`

    echo $socketPath
}

function start_ssh_agent() {
    echo "Initializing new SSH Agent..."
    /usr/bin/ssh-agent | sed 's/^echo/#echo/' > "$SSH_ENV"
    echo "Succeeded!"

    chmod 600 "$SSH_ENV"
    . "$SSH_ENV" > /dev/null
}

function setup_ssh_agent() {
    # First, see whether SSH_AUTH_SOCK points to a valid agent.
    if [[ ! -S "$SSH_AUTH_SOCK" ]]; then
        # Try to establish a connection with an agent (if one is running).
        agents=$(find_ssh_agents | tr ' ' '\n')
        if [[ ! -n "$agents" ]]; then
            start_ssh_agent
            return 0
        fi

        log_debug_message "creating new symlink for existing ssh agent"
        ln -sf $(echo "$agents" | head -n 1) "$SSH_AUTH_SOCK"

        # Let's also make sure to delete all the other ssh agents that may be running.
        echo "$agents" | tail -n +2 | while read -r agent_socket; do
            if [[ -S "$agent_socket" ]]; then
                log_debug_message "todo: kill ssh agent at $agent_socket"

                # TODO: This won't work because SSH_AGENT_PID is required to kill in this way.
                # But, it's uncertain whether the PID is predictable, given manual testing may
                # have caused it to fail.                
                # SSH_AUTH_SOCK="$agent_socket" ssh-agent -k 2>/dev/null
            fi
        done
        

        return 0
    else
        log_debug_message "SSH_AUTH_SOCK valid"
    fi
    
    # Now that we're talking to an agent, let's see if we have any keys loaded.
    ssh-add -l
}

setup_ssh_agent

unset setup_ssh_agent
unset start_ssh_agent
unset find_ssh_agents
unset SSH_ENV
