# Sanitizing of the public key file.

load ../lib/bats-helpers

@test "key file with a blank line: removes only that key" {
    cat > "$BATS_TEST_TMPDIR/key.pub" <<EOF

$(cat keys/old.pub)
EOF
    run_script y "$BATS_TEST_TMPDIR/key.pub"
    assert_status 0
    assert_keys login other deploy
}

@test "key file with two keys: exits 2 and removes nothing" {
    cat > "$BATS_TEST_TMPDIR/key.pub" <<EOF
$(cat keys/old.pub)
$(cat keys/other.pub)
EOF
    run_script y "$BATS_TEST_TMPDIR/key.pub"
    assert_status 2
    assert_keys login old other deploy
}

@test "key file with options: removes only that key" {
    cat > "$BATS_TEST_TMPDIR/key.pub" <<EOF
restrict $(cat keys/other.pub)
EOF
    run_script y "$BATS_TEST_TMPDIR/key.pub"
    assert_status 0
    assert_keys login old deploy
}
