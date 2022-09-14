#!/bin/sh
##############################################################################
# If not stated otherwise in this file or this component's LICENSE file the
# following copyright and licenses apply:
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
##############################################################################



. /etc/include.properties

#Log framework to print timestamp and source script name
swupdateLog()
{
    echo "`/bin/timestamp`: $0: $*"
}

echo "STATE RED RECOVERY, Initiating recovery software download"
RDKVFW_UPGRADER=$(tr181 Device.DeviceInfo.X_RDKCENTRAL-COM_RFC.Feature.RDKFirmwareUpgrader.Enable 2>&1)
if [ -z "$RDKVFW_UPGRADER" ]; then
    RDKVFW_UPGRADER="false"
fi

DIRECTCDN=$(tr181 -g Device.DeviceInfo.X_RDKCENTRAL-COM_RFC.Feature.SWDLDirect.Enable 2>&1)
if [ -z "$DIRECTCDN" ]; then
    DIRECTCDN="false"
fi

XCONF_BIN="/usr/bin/rdkvfwupgrader"
SCRIPT_METHODE_DOWNLOAD="true"
if [ "x$RDKVFW_UPGRADER" = "xtrue" ] && [ "$DIRECTCDN" != "true"  ]; then
    if [ -f $XCONF_BIN ]; then
        SCRIPT_METHODE_DOWNLOAD="false"
    else
        swupdateLog "Missing $XCONF_BIN, failover to script"
    fi
fi

if [ "x$SCRIPT_METHODE_DOWNLOAD" = "xfalse" ]; then
    sleep 3 # Added delay to exit previous process successfully
    $XCONF_BIN "3" "6" >> /opt/logs/swupdate.log 2>&1 &
    sleep 1
    rdkvpid=`pidof rdkvfwupgrader`
    swupdateLog "rdkvpid=$rdkvpid"
    wait $rdkvpid
    result=$?
    if [ $result -eq 1 ]; then
        swupdateLog "rdkvfwupgrader return 1 so exiting"
        exit 0
    fi
    if [ $result -ne 0 ]; then
        swupdateLog "curl_result = $result, failover to script"
        swupdateLog "Triggering failover to deviceInitiatedFWDnld.sh with no retries"
        sh $RDK_PATH/deviceInitiatedFWDnld.sh 3 6 >> /opt/logs/swupdate.log 2>&1 &
        exit 0
    else
        swupdateLog "Download return curl_result=$result"
        exit 0
    fi
else
    sh $RDK_PATH/deviceInitiatedFWDnld.sh 3 6 >> /opt/logs/swupdate.log 2>&1
fi
