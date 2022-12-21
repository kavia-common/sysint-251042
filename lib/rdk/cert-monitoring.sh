#!/bin/sh

source /etc/device.properties
STATIC_CERT_FOLDER=/etc/ssl/certs
SEED_CERT_FOLDER=/etc/ssl/certs

if [ "x$DEVICE_TYPE" = "xhybrid" ] || [ "x$DEVICE_TYPE" = "xmediaclient" ]; then
   DYNAMIC_CERT_FOLDER=/opt/certs
   CERT_INFO_LOG=/opt/logs/certinfo.txt
fi

if [ ! -f $CERT_INFO_LOG ]; then
    touch $CERT_INFO_LOG
fi

logMessage()
{
    echo "`/bin/timestamp`: $0: $*" >> $CERT_INFO_LOG
}


# Check for openssl support
openssl version
openssl_stat=$?
if [ "0x$openssl_stat" == "0x0" ]; then
    openssl_support=1
    logMessage "Openssl is supported."
else
    openssl_support=0
    logMessage "Openssl is not supported"
    exit 0
fi

check_cert_start_end_date()
{
       if [ "x$4" == "xpkcs12" ]; then
           {
              post_start_date=$(openssl $4 -nokeys -in $1/$2 -nodes -passin pass:$(rdkssacli "{STOR=GET,SRC=$3,DST=/dev/stdout}") | openssl x509 -noout -startdate)
              post_end_date=$(openssl $4 -nokeys -in $1/$2 -nodes -passin pass:$(rdkssacli "{STOR=GET,SRC=$3,DST=/dev/stdout}") | openssl x509 -noout -enddate)
           }
       elif [ "x$4" == "xx509" ]; then
           {
              post_start_date=$(openssl $4 -in $1/$2 -noout -startdate)
              post_end_date=$(openssl $4 -in $1/$2 -noout -enddate)
           }
        fi
       logMessage "############### $5 ###############"
       logMessage "$5 start date $post_start_date"
       logMessage "$5 end date $post_end_date"
}

ott_apps_xpki_static_cert()
{
  STATIC_CERT=ottstaticcert.p12
  PASSCODE=dpemefplrxuc
  CERT_FORMAT=pkcs12
  LOG_LINE=" OTT_APPS_XPKI_STATIC_CERT "
  if [ -f $STATIC_CERT_FOLDER/$STATIC_CERT ]; then
      check_cert_start_end_date $STATIC_CERT_FOLDER $STATIC_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $STATIC_CERT_FOLDER/$STATIC_CERT not found"
  fi
}

ott_apps_xpki_seed_cert()
{
  OTT_SEED_CERT=ottseed.p12
  PASSCODE=nklnazlrtlga
  CERT_FORMAT=pkcs12
  LOG_LINE=" OTT_APPS_XPKI_SEED_CERT "
  if [ -f $SEED_CERT_FOLDER/$OTT_SEED_CERT ]; then
     check_cert_start_end_date $SEED_CERT_FOLDER $OTT_SEED_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $SEED_CERT_FOLDER/$OTT_SEED_CERT not found"
  fi
}

ott_apps_xpki_dynamic_cert()
{
  DYN_CERT=$(find $DYNAMIC_CERT_FOLDER/* -iname "ott*.pk12" | cut -d "/" -f4)
  PASSCODE=jsesergmgwxr
  CERT_FORMAT=pkcs12
  LOG_LINE=" OTT_APPS_XPKI_DYNAMIC_CERT "
  if [ -f $DYNAMIC_CERT_FOLDER/$DYN_CERT ]; then
      check_cert_start_end_date $DYNAMIC_CERT_FOLDER $DYN_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $DYNAMIC_CERT_FOLDER/$DYN_CERT not found"
  fi
}

device_xpki_static_cert()
{
  STATIC_CERT=staticXpkiCrt.pk12
  PASSCODE=mamjwwgtfwpa
  CERT_FORMAT=pkcs12
  LOG_LINE=" DEVICE_XPKI_STATIC_CERT "
  if [ -f $STATIC_CERT_FOLDER/$STATIC_CERT ]; then
      check_cert_start_end_date $STATIC_CERT_FOLDER $STATIC_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $STATIC_CERT_FOLDER/$STATIC_CERT not found"
  fi
}

device_xpki_seed_cert()
{
  DEVICE_SEED_CERT=xpic.p12
  PASSCODE=evcdkjnofwvy
  CERT_FORMAT=pkcs12
  LOG_LINE=" DEVICE_XPKI_SEED_CERT "
  if [ -f $SEED_CERT_FOLDER/$DEVICE_SEED_CERT ]; then
      check_cert_start_end_date $SEED_CERT_FOLDER $DEVICE_SEED_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $SEED_CERT_FOLDER/$DEVICE_SEED_CERT not found"
  fi
}

device_xpki_dynamic_cert()
{
  DYN_CERT=$(find $DYNAMIC_CERT_FOLDER/* -iname "dev*.pk12" | cut -d "/" -f4)
  PASSCODE=kquhqtoczcbx
  CERT_FORMAT=pkcs12
  LOG_LINE=" DEVICE_XPKI_DYNAMIC_CERT "
  if [ -f $DYNAMIC_CERT_FOLDER/$DYN_CERT ]; then
      check_cert_start_end_date $DYNAMIC_CERT_FOLDER $DYN_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $DYNAMIC_CERT_FOLDER/$DYN_CERT not found"
  fi
}

snmpV3_static_cert()
{
  SNMP_CERT_FOLDER=/etc/ssl/certs/snmp/tls/certs/
  STATIC_CERT=rdk-snmpv3-snmpd-xpki-v1.p12
  CERT_FORMAT=pkcs12
  PASSCODE=xitqufbhbmtq
  LOG_LINE=" SNMP_V3_STATIC_CERT "
  if [ -f $SNMP_CERT_FOLDER/$STATIC_CERT ]; then
      check_cert_start_end_date $SNMP_CERT_FOLDER $STATIC_CERT $PASSCODE $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $SNMP_CERT_FOLDER/$STATIC_CERT not found"
  fi
}

state_red_cert()
{
  STATIC_CERT=statered.pem
  CERT_FORMAT=x509
  LOG_LINE=" STATE_RED_STATIC_CERT "
  if [ -f $STATIC_CERT_FOLDER/$STATIC_CERT ]; then
      check_cert_start_end_date $STATIC_CERT_FOLDER $STATIC_CERT 0 $CERT_FORMAT $LOG_LINE
  else
      logMessage "############### $LOG_LINE ###############"
      logMessage "$LOG_LINE: $STATIC_CERT_FOLDER/$STATIC_CERT not found"
  fi
}


device_xpki_static_cert
device_xpki_seed_cert
ott_apps_xpki_static_cert
ott_apps_xpki_seed_cert
snmpV3_static_cert
state_red_cert
device_xpki_dynamic_cert
ott_apps_xpki_dynamic_cert

exit 0
