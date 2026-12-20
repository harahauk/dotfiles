#!/usr/bin/env bash
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder
#say cache flush completed successfully