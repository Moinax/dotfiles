#!/bin/bash
# T3 Code's port on ufw, opened on tailscale0 only.
#
# The app listens on 0.0.0.0:3773, and the other machines reach it over the
# tailnet: `tailscale serve` on 443, or the 100.x address directly. Both arrive
# on tailscale0. tailscaled's own ts-input chain already accepts that interface
# ahead of ufw, but only in its default netfilter mode. This rule keeps the port
# reachable without depending on that.
#
# No LAN rule, on purpose. Two machines on the same LAN still talk over Tailscale
# directly (WireGuard on the LAN addresses, decapsulated on tailscale0), so a LAN
# rule adds no path the tailnet lacks. Deriving the subnet from the current
# network would also open the port to whatever network a laptop is on when
# `dots update` runs, a hotel's included, and keep it open.
#
# Requires common.sh (print helpers, track_warning, command_exists) to be sourced.

T3CODE_PORT=3773

t3code_firewall_supported() {
    command_exists ufw
}

# Read from ufw's own rule files, which the ufw package ships world-readable and
# ufw keeps that way when it rewrites them, so checking needs no sudo. An
# unreadable file reads as missing, which costs one redundant (deduplicated) allow.
t3code_firewall_needs_setup() {
    t3code_firewall_supported || return 1
    ! grep -qsF -- "-A ufw-user-input -i tailscale0 -p tcp --dport $T3CODE_PORT -j ACCEPT" /etc/ufw/user.rules
}

# Applies to the live ruleset when ufw is active, and only persists when it is
# not. ufw skips a rule it already has, so re-running is harmless.
apply_t3code_firewall() {
    t3code_firewall_supported || return 0
    sudo ufw allow in on tailscale0 to any port "$T3CODE_PORT" proto tcp comment 'T3 Code over Tailscale' > /dev/null || {
        track_warning "Could not open T3 Code's port $T3CODE_PORT on tailscale0"
        return 1
    }
    print_success "T3 Code port $T3CODE_PORT open on tailscale0"
}
