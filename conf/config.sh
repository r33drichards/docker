#!/bin/sh
# shellchecK disable=SC3028,SC2039

########################################
###                                  ###
### DON'T EDIT THIS FILE AFTER BUILD ###
###                                  ###
###    USE ENVIRONMENT VARIABLES     ###
###              INSTEAD             ###
###                                  ###
########################################



# Default variables
INSP_SERVER_HOSTNAME=$(hostname)
cat <<EOF
# Network section
<define name="hostname" value="${INSP_SERVER_HOSTNAME:-irc}">
<define name="netsuffix" value="${INSP_NET_SUFFIX:-.example.com}">
<define name="netname" value="${INSP_NET_NAME:-ExampleNet}">
<define name="servername" value="${INSP_SERVER_NAME:-&hostname;&netsuffix;}">

# Admin section
<define name="adminname" value="${INSP_ADMIN_NAME:-Adam Inistrator}">
<define name="admindesc" value="${INSP_ADMIN_DESC:-Supreme Overlord}">
<define name="adminemail" value="${INSP_ADMIN_EMAIL:-noreply@&servername;}">

# Connect block section
<define name="usednsbl" value="${INSP_ENABLE_DNSBL:-yes}">
<define name="maxchans" value="${INSP_MAXCHANS:-256}">
<define name="connecthash" value="${INSP_CONNECT_HASH}">
<define name="connectpassword" value="${INSP_CONNECT_PASSWORD}">
EOF

# Include custom configurations if conf.d exists
if [ -d "${INSPIRCD_ROOT}"/conf.d ]; then
    find "${INSPIRCD_ROOT}"/conf.d -name '*.conf' | while read -r file; do echo "<include file=\"$file\">"; done
fi

# Include custom configurations from docker secrets. (For example for further oper configs)
if [ -d /run/secrets ]; then
    find /run/secrets -name '*.conf' | while read -r file; do echo "<include file=\"$file\">"; done
fi

# Space for further configs

# Topic limit 1536 (maxline 2048). 128 KiB was tried (#24/#25): setting a
# 128 KiB topic disconnected the WeeChat codex bridge; 1000 chars verified OK.
# config.sh is included before inspircd.conf's
# <limits> tag and InspIRCd uses only the first <limits> tag, so this
# must replicate every limit from inspircd.conf. This also applies
# when the persistent volume's inspircd.conf is user-customised and
# checksum-seeding does not overwrite it.
cat <<'LIMITS'
<limits maxaway="200" maxchan="60" maxhost="64" maxuser="10"
        maxkey="30" maxkick="300" maxmodes="20" maxnick="30"
        maxquit="300" maxreal="130" maxline="131584"
        maxtopic="131072">
LIMITS
