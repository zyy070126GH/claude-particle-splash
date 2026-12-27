#!/bin/bash
launchctl bootout "gui/$(id -u)/local.claudesplash"
rm -rf "$HOME/.claude-splash" "$HOME/Library/LaunchAgents/local.claudesplash.plist"
