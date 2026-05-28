#!/bin/bash

SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
cd "$(dirname "$SELF")"

PACKAGES=(
    git
    tmux
    bash
    vim
)

setup(){
    tmux new-session -d -s chat

    tmux split-window -h -p 20 -t chat:0.0
    tmux split-window -v -p 15 -t chat:0.1
    tmux split-window -v -p 15 -t chat:0.0

    tmux send-keys -t chat:0.0 "vim $SELF" Enter
    tmux send-keys -t chat:0.2 "clear && bash $SELF read_file" Enter
    tmux send-keys -t chat:0.3 "clear && bash $SELF msg" Enter

    bash "$SELF" &
    tmux attach -t chat
    exec bash "$SELF" setup
}

reset(){
    echo test >> /dev/null
    tmux kill-session -t chat
}

loop(){
    package_check
    git_check
    sleep 5
    exec bash "$SELF"
}

msg(){
    read -rp "> " input
    echo "# $input" >> "$SELF"
    clear && exec bash "$SELF" msg
}

read_file(){
    clear
    tail -n 5 "$SELF"
    sleep 5
    exec bash "$SELF" read_file
}

package_check(){
    for pkg in "${PACKAGES[@]}"; do
        if ! apk info -e "$pkg" >/dev/null 2>&1; then
            apk add "$pkg" >/dev/null 2>&1
        fi
    done
}

git_check(){
    git fetch >/dev/null 2>&1
    LOCAL=$(git rev-parse HEAD)
    REMOTE=$(git rev-parse @{u})
    STASH_RESULT=$(git stash 2>&1)
    RESET=0

    if [ "$LOCAL" != "$REMOTE" ]; then
        git pull >/dev/null 2>&1
        if git diff HEAD~1 -- "$SELF" | grep "^+" | grep -v "^+#" | grep -v "^+++" >/dev/null 2>&1; then
            RESET=1
        fi
        if echo "$STASH_RESULT" | grep -q "No local changes"; then
            :
        elif ! git stash pop >/dev/null 2>&1; then
            git stash drop >/dev/null 2>&1
        else
            git add "$SELF"
            git commit -m "msg" >/dev/null 2>&1
            git push >/dev/null 2>&1
        fi

    elif ! echo "$STASH_RESULT" | grep -q "No local changes"; then
        git stash pop >/dev/null 2>&1
        git add "$SELF"
        git commit -m "msg" >/dev/null 2>&1
        git push >/dev/null 2>&1
    fi

    if [ "$RESET" = "1" ]; then
      reset
    fi
}

case "$1" in
    setup) setup ;;
    msg) msg ;;
    read_file) read_file ;;
    *) loop ;;
esac
exit 0


# Say hi
# or edit the code
# if you want
