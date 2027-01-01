# Mode of the remote authorized_keys file is limited after a key is removed.

load ../lib/bats-helpers

assert_mode() {
    local actual
    actual=$(bin/show_vm | sed -n 's/^mode: *//p')
    [ "$actual" = "$1" ] && return
    printf 'expected mode: %s\nactual mode:   %s\noutput:\n%s\n' "$1" "$actual" "$output"
    return 1
}

# Log in with vm/login, which depends on the authorized_keys file that the script edits
assert_login_works() {
    bin/ssh revoke-vm true && return
    printf 'vm/login cannot log in\n'
    bin/show_vm
    return 1
}

@test "removing a key leaves authorized_keys with mode 600" {
    assert_mode 600
    run_script y keys/old.pub
    assert_status 0
    assert_keys login other deploy
    assert_mode 600
}

@test "the remaining login key still works after removing another key" {
    assert_login_works
    run_script y keys/old.pub
    assert_status 0
    assert_keys login other deploy
    assert_login_works
}
