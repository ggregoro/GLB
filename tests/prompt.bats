#!/usr/bin/env bats
#
# Tests for lib/prompt.sh's glb_install_starship: already-installed
# detection and the --dry-run path. curl/sh are always stubbed - real
# installs are covered by manual verification, not this suite.
#
# The "not yet installed" scenarios override glb_command_exists as a
# test double, since the machine running this suite may genuinely
# already have a real starship binary on PATH.

load 'test_helper'

setup() {
    glb_setup_sandbox
    source "$GLB_ROOT/lib/logging.sh"
    source "$GLB_ROOT/lib/utils.sh"
    source "$GLB_ROOT/lib/prompt.sh"
}

teardown() {
    glb_teardown_sandbox
}

@test "skips install when starship is already on PATH" {
    stub_command starship 'exit 0'

    run glb_install_starship

    [ "$status" -eq 0 ]
    [[ "$output" == *"Already installed: starship"* ]]
}

@test "installs by piping the install script to sh when not already present" {
    glb_command_exists() { [[ "$1" != "starship" ]]; }
    stub_command curl 'echo "curl $*" >> "$TEST_TMP/calls"; exit 0'
    stub_command sh 'echo "sh ran" >> "$TEST_TMP/calls"; exit 0'

    run glb_install_starship

    [ "$status" -eq 0 ]
    grep -q "curl -fsS https://starship.rs/install.sh" "$TEST_TMP/calls"
    grep -q "sh ran" "$TEST_TMP/calls"
}

@test "dry-run: announces it would install without touching curl/sh" {
    glb_command_exists() { [[ "$1" != "starship" ]]; }

    run glb_install_starship "--dry-run"

    [ "$status" -eq 0 ]
    [[ "$output" == *"Would install: starship"* ]]
}

@test "dry-run: still reports an already-installed starship as such" {
    stub_command starship 'exit 0'

    run glb_install_starship "--dry-run"

    [ "$status" -eq 0 ]
    [[ "$output" == *"Already installed: starship"* ]]
    [[ "$output" != *"Would install"* ]]
}

# --- glb_update_starship ---------------------------------------------------

@test "update: no-op when starship isn't on PATH" {
    glb_command_exists() { [[ "$1" != "starship" ]]; }
    stub_command curl 'echo "curl called" >> "$TEST_TMP/calls"; exit 0'

    run glb_update_starship

    [ "$status" -eq 0 ]
    [ ! -f "$TEST_TMP/calls" ]
}

@test "update: re-runs the install script when starship is already installed" {
    stub_command starship 'exit 0'
    stub_command curl 'echo "curl $*" >> "$TEST_TMP/calls"; exit 0'
    stub_command sh 'echo "sh ran" >> "$TEST_TMP/calls"; exit 0'

    run glb_update_starship

    [ "$status" -eq 0 ]
    [[ "$output" == *"Updated starship"* ]]
    grep -q "curl -fsS https://starship.rs/install.sh" "$TEST_TMP/calls"
    grep -q "sh ran" "$TEST_TMP/calls"
}

@test "update: reports failure when the installer fails" {
    stub_command starship 'exit 0'
    stub_command curl 'exit 0'
    stub_command sh 'exit 1'

    run glb_update_starship

    [ "$status" -eq 1 ]
    [[ "$output" == *"Failed to update starship"* ]]
}

# --- a failed download is a failure ------------------------------------------

@test "install: reports failure when the installer can't be downloaded" {
    glb_command_exists() { [[ "$1" != "starship" ]]; }
    stub_command curl 'exit 6'
    stub_command sh 'exit 0'

    run glb_install_starship

    [ "$status" -eq 1 ]
    [[ "$output" == *"Failed to install starship"* ]]
    [[ "$output" != *"Installed starship"* ]]
}

@test "update: reports failure when the installer can't be downloaded" {
    stub_command starship 'exit 0'
    stub_command curl 'exit 6'
    stub_command sh 'exit 0'

    run glb_update_starship

    [ "$status" -eq 1 ]
    [[ "$output" == *"Failed to update starship"* ]]
}

# --- glb_configure_starship: backups -----------------------------------------

@test "configure: backs up an existing config" {
    mkdir -p "$HOME/.config"
    echo original > "$HOME/.config/starship.toml"

    run glb_configure_starship <<< 1

    [ "$status" -eq 0 ]
    [ ! -e "$HOME/.config/starship.toml" ]
    [ "$(cat "$HOME/.config/starship.toml.glb-backup")" = "original" ]
}

@test "configure: after a restore, keeps the original backup and drops only the link" {
    mkdir -p "$HOME/.config"
    echo original > "$HOME/.config/starship.toml.glb-backup"
    echo profile > "$TEST_TMP/profile.toml"
    ln -s "$TEST_TMP/profile.toml" "$HOME/.config/starship.toml"
    stub_command starship 'echo preset > "$4"'

    run glb_configure_starship <<< 2

    [ "$status" -eq 0 ]
    [ "$(cat "$HOME/.config/starship.toml.glb-backup")" = "original" ]
    [ "$(cat "$TEST_TMP/profile.toml")" = "profile" ]
    [ ! -L "$HOME/.config/starship.toml" ]
    [ "$(cat "$HOME/.config/starship.toml")" = "preset" ]
}

@test "configure: run again and again, never overwrites any backup" {
    mkdir -p "$HOME/.config"
    for content in original second third; do
        echo "$content" > "$HOME/.config/starship.toml"
        run glb_configure_starship <<< 1
        [ "$status" -eq 0 ]
    done

    [ "$(cat "$HOME/.config/starship.toml.glb-backup")" = "original" ]
    [ "$(cat "$HOME/.config/starship.toml.glb-backup.1")" = "second" ]
    [ "$(cat "$HOME/.config/starship.toml.glb-backup.2")" = "third" ]
}
