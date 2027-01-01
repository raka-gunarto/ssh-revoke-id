# Basic behavior of ssh-revoke-id. These should pass with the original script.

load ../lib/bats-helpers

@test "removes a public key" {
    run_script y keys/old.pub
    assert_status 0
    assert_keys login other deploy
}

@test "removes the matching key when given a private key" {
    run_script y keys/old
    assert_status 0
    assert_keys login other deploy
}

@test "changes nothing when the answer is n" {
    run_script n keys/old.pub
    assert_output_has "Operation cancelled"
    assert_keys login old other deploy
}

@test "warns when revoking the key used to log in" {
    run_script n vm/login.pub
    assert_output_has "may lock you out"
    assert_keys login old other deploy
}

@test "does not warn when revoking a different key" {
    run_script n keys/old.pub
    assert_output_has "Operation cancelled"
    [[ "$output" != *"may lock you out"* ]]
}

@test "exits 3 when the key is not on the server" {
    ssh-keygen -q -t ed25519 -N '' -f "$BATS_TEST_TMPDIR/absent"
    run_script y "$BATS_TEST_TMPDIR/absent.pub"
    assert_status 3
    assert_keys login old other deploy
}

@test "exits 2 when the file is not a key" {
    run_script y README.md
    assert_status 2
    assert_keys login old other deploy
}

@test "key file with a comment line: removes only that key" {
    cat > "$BATS_TEST_TMPDIR/key.pub" <<EOF
# my old key
$(cat keys/old.pub)
EOF
    run_script y "$BATS_TEST_TMPDIR/key.pub"
    assert_status 0
    assert_keys login other deploy
}
