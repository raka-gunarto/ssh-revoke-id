# Sourced by the commands in bin. Loads and checks test.conf.

# $0 is the bin/ command that loaded this file, so its parent directory is test/
DIR=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)

if [ ! -f "$DIR/test.conf" ]; then
    echo "$DIR/test.conf not found. Copy test.conf.distrib to test.conf and modify it for your environment." >&2
    exit 1
fi

# Clear the settings first, so that values from the environment cannot hide a missing one
SETTINGS="VM_HOST VM_PORT VM_USER VM_ADMIN SCRIPT"
unset $SETTINGS
. "$DIR/test.conf"

# Stop at the first setting that is missing or empty
for name in $SETTINGS; do
    eval ": \"\${$name:?is not set in \$DIR/test.conf}\""
done

case "$VM_USER" in
    root|*[!a-z0-9_-]*)
        echo "VM_USER in test.conf must be a plain, non-root user name." >&2
        exit 1 ;;
esac

PATH="$DIR/bin:$PATH"

# Run ssh as the test user with one of the keys in vm/, ignoring ~/.ssh/config.
# Usage: vm_ssh <key-name> [ssh arguments]
vm_ssh() {
    key=$1
    shift
    /usr/bin/ssh -F /dev/null \
        -o HostName="$VM_HOST" -o Port="$VM_PORT" -o User="$VM_USER" \
        -o IdentityFile="\"$DIR/vm/$key\"" -o IdentitiesOnly=yes \
        -o UserKnownHostsFile="\"$DIR/vm/known_hosts\"" -o StrictHostKeyChecking=accept-new \
        -o BatchMode=yes "$@"
}
