#!/bin/bash -e
# Purpose: Upgrade pre-release BMCs with items needed for IBM service user
# This can be removed when there is no longer a direct upgrade path for BMCs
# which were installed with pre-release images.

# Create groups if not already present. Specifically look for ":" after group
# to ensure we don't match with a partial group name
# (i.e. hostconsole / hostconsoleaccess)
for i in shellaccess hostconsole hypervisorconsole priv-oemibmserviceagent; do
    if grep -q $i: /etc/group; then
        echo "$i already exists"
    else
        echo "$i does not exist, add it"
        groupadd -f $i
    fi
done

# Add the root user to the groups
# Adding a user to a group it's already in does no harm so just keep it simple
for i in shellaccess hostconsole hypervisorconsole; do
    echo "add root and service to group $i"
    usermod -a -G $i root
    usermod -a -G $i service
done

# Change the root user to priv-oemibmserviceagent, but only if it is priv-admin
if id -nG root | grep -q "priv-admin"; then
    echo "Changing root from priv-admin to priv-oemibmserviceagent"
    usermod -G $(id -nG root | sed s/priv-admin/priv-oemibmserviceagent/ | tr ' ' ',') root
else
    echo "root not in priv-admin"
fi

# Change the service user to priv-oemibmserviceagent if it is priv-admin
if id -nG service | grep -q "priv-admin"; then
    echo "Changing service from priv-admin to priv-oemibmserviceagent"
    usermod -G $(id -nG service | sed s/priv-admin/priv-oemibmserviceagent/ | tr ' ' ',') service
else
    echo "service not in priv-admin"
fi

# Populate the service user's home directory, if not already present
if ! test -d /home/service; then
    echo "Adding /home/service directory"
    mkdir /home/service/
    chown service:service /home/service
else
    echo "/home/service directory already exists"
fi

servicehomedir=`grep ^service: /etc/passwd | cut -d: -f6`
if test ${servicehomedir} != /home/service; then
  echo "Changing service account home directory to /home/service"
  usermod --home /home/service service
fi

if test ! -f /home/service/.profile; then
  echo "Adding /home/service/.profile"
  echo "/usr/bin/sudo -i;exit" >/home/service/.profile
  chown service:service /home/service/.profile
fi

# Releases before FW1110 used the hostconsoleaccess group to control access
# to the host console.  The OpenBMC community uses the hostconsole group, so
# FW1110 and later will use that.
# This code helps migrate user accounts.
# This code is only needed when there is a migration path from earlier
# systems to FW11xx systems.
# List all users that might be in the old hostconsoleaccess group
userlist=root
while read line; do
  uid=`cut -d: -f3 <<<$line`
  if test $uid -ge 1000; then
    user=`cut -d: -f1 <<<$line`
    userlist="$userlist $user"
  fi
done </etc/passwd
# For each user, if needed, add to the hostconsole group
for user in $userlist; do
  usergroups=`groups $user`
  if grep -q hostconsoleaccess <<<$usergroups; then
    echo Adding $user to hostconsole group because it had hostconsoleaccess
    usermod --append --groups hostconsole $user
  fi
done

# Fixup so the service user can write into hostfw patch directories.
if id -nG service | grep -q "root"; then
    # Add the service user to the root group.
    usermod -a -G root service
fi
if test -d /media/hostfw/patch-a; then
    if test 'drwxr-xr-x' = $(ls -ld /media/hostfw/patch-a | cut -c1-10); then
        # Allow group members to write into the patch directories.
        # Note these directories are owned by the "root group, of which "service" is now a member.
        chmod -R g+w /media/hostfw/patch-?
        if test $((ls /media/hostfw/patch-a; ls /media/hostfw/patch-b) | wc -l) != 0; then
            # Modify patch files (if any) to be owned by the service user.
            chown -R service /media/hostfw/patch-?/*
        fi
    fi
fi

# Fixup the admin account HOME, as needed.  On some systems, the admin account
# was mistakenly created as HOME=/.  Change that to /home/admin.  Also handle
# cases where admin is already fixed up or is deleted.
admin_homedir=`grep ^admin: /etc/passwd | cut -d: -f6` || true
if test "${admin_homedir}" != ""; then
    # admin user exists
    if ! test -d /home/admin; then
        echo "Creating directory /home/admin"
        mkdir /home/admin/
        cp /etc/skel/.* /home/admin/
	chown admin:admin /home/admin /home/admin/.*
    fi
    if test ${admin_homedir} = "/"; then
        echo "Changing admin home directory to /home/admin"
        usermod --home /home/admin admin
    fi
fi
