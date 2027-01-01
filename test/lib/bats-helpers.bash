# Shared by the .bats files. Each one loads this with: load ../lib/bats-helpers

# Runs before every test, from the test directory (the parent of lib)
setup() {
    cd "$(dirname "${BASH_SOURCE[0]}")/.."
    bin/reset_vm
}

# Run the script with one key file, answering its confirmation prompt.
# Usage: run_script[y<y|n> <key-file>
run_script() {
    run bin/run_script "$2" <<< "$1"
}

assert_status() {
    [ "$status" -eq "$1" ] && return
    printf 'expected status: %s\nactual status:   %s\noutput:\n%s\n' "$1" "$status" "$output"
    return 1
}

assert_output_has() {
    [[ "$output" == *"$1"* ]] && return
    printf 'expected output to contain: %s\noutput:\n%s\n' "$1" "$output"
    return 1
}

# Check exactly which keys remain on the VM, by comment, in order
assert_keys() {
    local actual
    actual=$(bin/show_vm | sed -n 's/^keys: *//p' | sed 's/ *$//')
    [ "$actual" = "$*" ] && return
    printf 'expected keys: %s\nactual keys:   %s\noutput:\n%s\n' "$*" "$actual" "$output"
    return 1
}
