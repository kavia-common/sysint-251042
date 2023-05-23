#!/bin/sh
##########################################################################
# If not stated otherwise in this file or this component's Licenses.txt
# file the following copyright and licenses apply:
#
# Copyright 2020 RDK Management
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
##########################################################################
if [ -f /etc/device.properties ];then
    . /etc/device.properties
fi

if [ -f /etc/rfc.properties ];then
    . /etc/rfc.properties
fi

REDIRECT_FILE="/dev/null"
TR181_BIN="/usr/bin/tr181 -g"
COLLECTD_BIN="/usr/sbin/collectd"
COLLECTD_CONF="/etc/collectd.conf"
TIMESTAMP=`date -u +%y%m%d-%H:%M:%S`
FILENAME=`basename $0`
PID="$$"
COLLECTD_TR181_NAME='Device.DeviceInfo.X_RDKCENTRAL-COM_RFC.Feature.collectd.Enable'

ENABLE_COLLECTD=`${TR181_BIN} ${COLLECTD_TR181_NAME} 2>&1 > ${REDIRECT_FILE}`

if [ "x$ENABLE_COLLECTD" != "xtrue" ]; then
    echo "${PID}: ${TIMESTAMP}: ${FILENAME}: RFC value for Collectd is $ENABLE_COLLECTD"
    echo "${PID}: ${TIMESTAMP}: ${FILENAME}: Disable Collectd on RDK Platforms!!!"
    systemctl stop collectd
    systemctl reset-failed collectd
else
    echo "${PID}: ${TIMESTAMP}: ${FILENAME}: RFC value for Collectd is $ENABLE_COLLECTD"
    echo "${PID}: ${TIMESTAMP}: ${FILENAME}: Enable Collectd on RDK Platforms..."
    ${COLLECTD_BIN} -C /etc/collectd.conf -f
fi