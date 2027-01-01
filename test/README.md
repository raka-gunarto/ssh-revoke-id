# ssh-revoke-id tests

This test suite tests `ssh-revoke-id` against a target host,
such as a disposable VM, over a real SSH connection.

Run everything from inside the `test` directory.

[Bats](https://github.com/bats-core/bats-core) version 1.4 or later is required.
The package is available as `bats` on many peopular distributions:

    # Debian, Ubuntu, Linux Mint
    sudo apt install bats
    
    # Arch, Manjaro
    sudo pacman -S bats
    
    # Fedora
    sudo dnf install bats
    
    # Rocky, AlmaLinux, CentOS Stream (needs the EPEL repository)
    sudo dnf install epel-release
    sudo dnf install bats

## Set up a fresh VM (once)

Once you have created a fresh VM image (or otherwise identified a target system), do:

1. Copy the settings template:

       cp test.conf.distrib test.conf

2. Modify `test.conf` for your environment
   Set `VM_HOST` to the IP address of your VM.
   The other defaults should suit most environments.
   Leave `test.conf.distrib` unchanged. Git ignores `test.conf`.

3. Run `bin/setup_vm`. It logs into the test VM as _root_ once to create the test user,
   so `ssh` may ask for the root password. Nothing else uses root. Example:

        $ bin/setup_vm
        root@192.168.182.121's password:
        VM ready: revoke-test@192.168.182.121 accepts vm/login and vm/control.

   There is no harm in re-running `bin/setup_vm` if something goes awry in your environment.

4. Run `bin/reset_vm && bin/show_vm`. You should see `login old other deploy` and mode `600`.
   Example:

        $ bin/reset_vm && bin/show_vm
        keys:  login old other deploy
        mode:  600
        umask: 0002


## Run the tests

Examples:

    bats bats                               # all tests, in file name order
    bats bats/000-basic.bats                # all tests in a single file
    bats -f "removes" bats/000-basic.bats   # only tests whose name matches

Every test starts by resetting the test user's `authorized_keys` in the VM to the same four keys.
To test another copy of the script, change `SCRIPT` in `test.conf`.

To run the script by hand and answer the prompt yourself:

    bin/reset_vm
    bin/run_script keys/old.pub
    bin/show_vm

## Keys

`keys/` holds the test keys, which are checked in so that they are the same for every run.
See `keys/README.md` for more info.

`vm/` holds the keys for access to your VM, and its `known_hosts`. `setup_vm` creates it, and Git ignores it.
The script under test logs in with key `vm/login`.
The test commands use key `vm/control`, so they still work if the script removes every key.

