#!/bin/sh
. /etc/device.properties

if [ "$DEVICE_NAME" == "XiOne" ]; then
    if [ ! -f "/opt/persistent/ip.${MOCA_INTERFACE}.0" ]; then
       exec /sbin/udhcpc -i ${MOCA_INTERFACE}:0 -p /tmp/udhcpc.${MOCA_INTERFACE}:0.pid --foreground; 
    fi
else
    /sbin/udhcpc -i ${MOCA_INTERFACE}:0 -p /tmp/udhcpc.${MOCA_INTERFACE}:0.pid --foreground
fi
