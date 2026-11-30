#!/bin/bash
# Make Hyprland draw again after a resume.
#
# Hyprland 0.57 schedules no frame when the seat comes back after a suspend, and
# hyprlock draws nothing until the frame callback of its last pre-suspend commit
# is answered. Nothing renders, so no callback comes: typed characters show no
# dots, a fingerprint match shows no message, and after a fingerprint unlock the
# panel still holds the lock frame. Only a pointer motion schedules a frame, and
# moving the mouse "unlocks" a session that was already unlocked.
#
# A cursor move schedules that frame without going through the damage path, so
# this warps the cursor onto its own position. hypridle runs it as
# after_sleep_cmd; see .claude/rules/lock-and-sleep.md.
set -u

# A frame scheduled while the session is still inactive is dropped, so wait for
# logind to hand the seat back. `auto` resolves to the display session from a
# user service too. 5s cap: past that, nudge anyway.
for _ in $(seq 50); do
    [ "$(loginctl show-session auto -p Active --value 2>/dev/null)" = yes ] && break
    sleep 0.1
done

# logind flips Active slightly before libseat tells Hyprland, so nudge twice.
for delay in 0 1; do
    sleep "$delay"
    pos=$(hyprctl cursorpos) || exit 0
    hyprctl dispatch "hl.dsp.cursor.move({ x = ${pos%%,*}, y = ${pos##* } })" >/dev/null
done
