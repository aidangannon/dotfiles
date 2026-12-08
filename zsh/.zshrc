[[ $- != *i* ]] && return

HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt APPEND_HISTORY
setopt SHARE_HISTORY

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

export PATH="/opt/nvim-linux-x86_64/bin:/opt/nvim/bin:$PATH"
export PATH="/usr/local/bin/tmux:$PATH"
export DOTNET_ROOT=$HOME/.dotnet
export PATH=$HOME/.dotnet:$PATH

if [[ "$OSTYPE" == "darwin"* ]]; then
    source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    source $(brew --prefix)/opt/fzf/shell/key-bindings.zsh
    source $(brew --prefix)/opt/fzf/shell/completion.zsh
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    source /usr/share/fzf/key-bindings.zsh
    source /usr/share/fzf/completion.zsh
fi

bindkey -v
export KEYTIMEOUT=1

function zle-line-init zle-keymap-select {
    case $KEYMAP in
        vicmd) echo -ne '\e[1 q';;
        viins|main) echo -ne '\e[5 q';;
    esac
}
zle -N zle-line-init
zle -N zle-keymap-select

autoload -Uz compinit
autoload -Uz bashcompinit
compinit
bashcompinit

eval "$(starship init zsh)"

alias ll='ls -alF'
alias git-up='git push --set-upstream origin'
alias git-rollback='git reset --hard'
alias netdbg='netcoredbg --interpreter=cli --attach'
alias nettest='dotnet test --filter '
alias nettest-dbg='VSTEST_HOST_DEBUG=1 dotnet test --filter '

trf() {
  local test=$(dotnet test --list-tests 2>/dev/null \
    | grep "^  " \
    | sed 's/^  //' \
    | fzf)
  if [ -n "$test" ]; then
    local dll=$(find . -path "*/bin/Debug/*.dll" | while read f; do
      name=$(basename "$f" .dll)
      echo "$test" | grep -q "^${name}\." && echo "$f" && break
    done)
    dotnet "$dll" -method "$test"
  fi
}

trf-dbg() {
  local test=$(dotnet test --list-tests 2>/dev/null \
    | grep "^  " \
    | sed 's/^  //' \
    | fzf)
  if [ -n "$test" ]; then
    local dll=$(find . -path "*/bin/Debug/*.dll" | while read f; do
      name=$(basename "$f" .dll)
      echo "$test" | grep -q "^${name}\." && echo "$f" && break
    done)
    dotnet "$dll" -method "$test" -waitForDebugger &
    local pid=$!
    sleep 1
    netcoredbg --interpreter=cli --attach $pid
    wait $pid
  fi
}
alias netrun-dbg='VSTEST_HOST_DEBUG=1 dotnet run'
unalias checkout 2>/dev/null
checkout() {
  local branch
  branch=$(git branch -a --format='%(refname:short)' | grep -v 'HEAD' | sed 's#^origin/##' | sort -u | fzf) || return
  git checkout "$branch"
}
alias merge='git merge $(git branch | fzf)'
alias add='git add $(git ls-files -m | fzf)'

show-commit() {
  local sha=$(git log --oneline --all --color=always \
    | fzf --ansi --no-sort --preview 'git show --stat --color=always {1}' \
    | awk '{print $1}')
  [ -n "$sha" ] && git show "$sha"
}

echo -e "\033[1;37m"
echo "                                                          "
echo "                                                          "
echo "                            oMMMMo                            "
echo "                    'MMMMM.         MMMMM'                    "
echo "                 WMM,                    ,MMM                 "
echo "              dMM                            MMx              "
echo "            kMx                                xMk            "
echo "          ,M0                                    0M;          "
echo "         xM,   KMMMMMMMMMMMMMMMMMMMMMM:           'Mk         "
echo "        kM.   lMMMMMMMMMMMMMMMMMMMMMMMMO           .MO        "
echo "       oM'     0MMMMMMMMMl   MMMMMMMMMMMc           .Mo       "
echo "      .Md                  .MMMMMMMMMMMMM.           oM.      "
echo "      dM                  ,MMMMX dMMMMMMMW            Mx      "
echo "      XK                 cMMMMM    MMMMMMMk           KX      "
echo "      WO                xMMMMMMO    KMMMMMM:          OW      "
echo "      XK               0MMMMMMx      oMMMMMM.         KX      "
echo "      dM.             NMMMO           ,MMMMMX         Mx      "
echo "      .Md            MMMM               MMMMMx       oM.      "
echo "       oM'          0MM;                 0MMMM;     .Mo       "
echo "        kM.                               lMMMM    .MO        "
echo "         xM,                               'MMMc  ,Mk         "
echo "          ,MK                                    0M,          "
echo "            xMk                                xMk            "
echo "              dMM                            MMd              "
echo "                 WMM;                    ;MMW                 "
echo "                    .MMMMM.        .MMMMM.                    "
echo "                            'MMMM'                            "
echo -e "\033[1;32m🚩 Wired In\033[0m"
echo ""

ydle() {
    tmux split-window -h -p 20 -c "$current_dir" \; \
        split-window -v -p 35 \; \
        select-pane -t 0 \; \
        split-window -v -p 15 -c "$current_dir" \; \
        select-pane -t 0 \; \
        send-keys -t 0 "nvim" C-m \; \
        send-keys -t 2 "cd $(pwd) && clear" C-m \; \
        send-keys -t 3 "cd ~ && clear" C-m \; \
        send-keys -t 1 "cd $(pwd) && claude --permission-mode plan" C-m
}

fkill() {
  local pid
  pid=$(ps aux | fzf --header='Select process to kill' | awk '{print $2}')
  if [[ -n "$pid" ]]; then
    kill -9 "$pid"
    echo "Killed process $pid"
  else
    echo "No process selected."
  fi
}

[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

function vi-yank-pbcopy {
  zle vi-yank
  print -rn -- "$CUTBUFFER" | pbcopy
}
zle -N vi-yank-pbcopy
bindkey -M vicmd 'y' vi-yank-pbcopy
bindkey -M visual 'y' vi-yank-pbcopy

function vi-yank-whole-line-pbcopy {
  zle vi-yank-whole-line
  print -rn -- "$CUTBUFFER" | pbcopy
}
zle -N vi-yank-whole-line-pbcopy
bindkey -M vicmd 'Y' vi-yank-whole-line-pbcopy


_grun_pick() {
  gh run list --limit 20 --json databaseId,status,conclusion,workflowName,headBranch,displayTitle \
    -q '.[] | [.databaseId, "\(.status)/\(.conclusion)", .workflowName, .headBranch, .displayTitle] | @tsv' \
    | fzf --delimiter '\t' --with-nth 2.. --header 'pick a run' | cut -f1
}

_grun_status() { gh run view "$1" --json status -q .status }

_GRUN_STEPS_JQ='
  def icon: if .status == "completed"
              then (if .conclusion == "success" then "✓" elif .conclusion == "skipped" then "-" else "X" end)
            elif .status == "in_progress" then "*"
            else "·" end;
  def noise: .status == "completed" and .conclusion != "failure"
             and (.name | test("^(Set up|Post |Complete|Initialize|Stop)"));
  "\(.workflowName) · \(.displayTitle) · \(.status) \(.conclusion)",
  (.jobs[] | "\n\(icon) \(.name)", (.steps[]? | select(noise | not) | "    \(icon) \(.name)"))
'

grun-steps() {
  local run=${1:-$(_grun_pick)}
  [ -z "$run" ] && return
  local out
  while :; do
    out=$(gh run view "$run" --json status,conclusion,workflowName,displayTitle,jobs -q "$_GRUN_STEPS_JQ")
    clear; print -r -- "$out"
    [[ $(_grun_status "$run") == completed ]] && break
    sleep 3
  done
}

_grun_new_lines() {
  local log
  log=$(gh api "repos/{owner}/{repo}/actions/jobs/$1/logs" 2>/dev/null) || { REPLY=$3; return }
  print -r -- "$log" | tail -n +$(( $3 + 1 )) | awk -v prefix="[$2] " '{print prefix $0}'
  REPLY=$(print -r -- "$log" | wc -l | tr -d ' ')
}

grun-logs() {
  local run=${1:-$(_grun_pick)}
  [ -z "$run" ] && return
  local -A lines_seen job_state
  local id state name run_state
  while :; do
    run_state=$(_grun_status "$run")
    while IFS=$'\t' read -r id state name; do
      if [[ $state != "${job_state[$id]}" ]]; then
        print -r -- "-- [$name] $state"
        job_state[$id]=$state
      fi
      [[ $state == queued ]] && continue
      _grun_new_lines "$id" "$name" "${lines_seen[$id]:-0}"
      lines_seen[$id]=$REPLY
    done < <(gh run view "$run" --json jobs -q '.jobs[] | [.databaseId, .status, .name] | @tsv')
    [[ $run_state == completed ]] && break
    sleep 2
  done
  gh run view "$run" --json conclusion -q '"run \(.conclusion)"'
}

spacectl-deny()
{
    local stack=$(spacectl stack list -o json --search "$1" | jq -r '.[].id' | fzf --prompt='stack> ')

    [[ -z $stack ]] && return

    local run=$(spacectl stack run list --id "$stack" -o json | jq -r '.[] | select(.state == "UNCONFIRMED") |"\(.id)  \(.createdAt | strftime("%Y-%m-%d %H:%M"))  \(.title)"' | fzf | awk '{print $1}')

    [[ -z $run ]] && return

    spacectl stack discard --id "$stack" --run "$run"
}


spacectl-approve()
{
    local stack=$(spacectl stack list -o json --search "$1" | jq -r '.[].id' | fzf --prompt='stack> ')

    [[ -z $stack ]] && return

    local run=$(spacectl stack run list --id "$stack" -o json | jq -r '.[] | select(.state == "UNCONFIRMED") |"\(.id)  \(.createdAt | strftime("%Y-%m-%d %H:%M"))  \(.title)"' | fzf | awk '{print $1}')

    [[ -z $run ]] && return

    spacectl stack approve --id "$stack" --run "$run"
}


spacectl-secret()
{
    local stack=$(spacectl stack list -o json --search "$1" | jq -r '.[].id' | fzf --prompt='stack> ')

    [[ -z $stack ]] && return

    local name=${2:-}
    [[ -z $name ]] && read "name?env var name> "
    [[ -z $name ]] && return

    local value
    read -s "value?value for $name> "
    echo
    [[ -z $value ]] && return

    spacectl stack environment setvar --id "$stack" --write-only "$name" "$value"
}


spacectl-delete-var()
{
    local stack=$(spacectl stack list -o json --search "$1" | jq -r '.[].id' | fzf --prompt='stack> ')

    [[ -z $stack ]] && return

    local name=${2:-$(spacectl stack environment list --id "$stack" 2>/dev/null | tail -n +2 | fzf --prompt='var> ' | awk '{print $1}')}

    [[ -z $name ]] && return

    spacectl stack environment delete --id "$stack" "$name"
}

spacectl-list-secrets()
{
    local stack=$(spacectl stack list -o json --search "$1" | jq -r '.[].id' | fzf --prompt='stack> ')

    [[ -z $stack ]] && return

    spacectl stack environment list --id "$stack"
}


pr-url()
{
    gh pr list --json title,url | jq -r '.[] | [.title,.url] | @tsv' | fzf --prompt='stack> ' -d '\t' | awk -F'\t' '{print $2}' | pbcopy
}


pr-branch()
{
    gh pr list --json title,headRefName | jq -r '.[] | [.title,.headRefName] | @tsv' | fzf --prompt='stack> ' -d '\t' | awk -F'\t' '{print $2}' | pbcopy
}

fzf-copy()
{
    if [[ "$OSTYPE" == "darwin"* ]]; then
        ls -a | fzf | pbcopy
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        ls -a | fzf | wl-copy
    fi

}

fzf-cd()
{
    local dir=$(ls -a | fzf)

    [[ -z $dir ]] && return

    cd $dir
}

[ -f "/home/aidan/.local/share/vastai/env.sh" ] && . "/home/aidan/.local/share/vastai/env.sh"  # vastai shell setup
