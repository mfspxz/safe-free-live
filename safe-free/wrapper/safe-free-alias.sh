#!/usr/bin/env bash
# safe-free-alias.sh
# Provides a safety alias to prevent accidental use of 'rm' in interactive shells.
#
# NOTE: This alias is intended for interactive shells only. 
# Scripts must call the 'safe-free' wrapper explicitly for any deletion 
# logic to ensure quarantine and ledgering are enforced.

if [[ $- == *i* ]]; then
    alias rm='echo "Use safe-free, not rm" && false'
fi
