# pvpBash

A one-file terminal chat app where the source code is the chat log.

![pvpBash screenshot](capture.png)

## The concept

Everything lives in a single bash script. The chat history is stored as comments at the bottom of the file. The file syncs to a shared git repo every time someone sends a message or edits the code.

The app is intentionally minimal to inspire changes. Everyone running it gets your changes live.

**The layout:**
- top left: vim, editing the source code
- bottom left: terminal
- top right: chat log
- bottom right: send a message

## Rules

rm -rf is discouraged, not because it's dangerous, but because it's unoriginal.

## Setup

You need:
- [VirtualBox](https://virtualbox.org)
- The `.ova` VM image (ask for the link)

1. Import the `.ova` into VirtualBox (File → Import Appliance)
2. Start the VM
3. Type `chat` and press enter

## How it works

- Messages are appended to the bottom of `chat.sh` as bash comments (`# your message`)
- Every message or code edit triggers a `git push` to the shared repo
- A background loop polls for remote changes every 5 seconds and pulls them
- If the pulled changes include code modifications, the app resets and reloads with the new version

## Playing around

Want to add something? Open vim (top left pane), edit `chat.sh`, save. Your changes get pushed and everyone gets them live.

Some ideas to get started:
- add usernames so the chatlog is more readable
- change the tmux layout
- add a new pane that does something useless
- change what happens when someone sends a message
