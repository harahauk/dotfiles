#!/bin/bash
sudo killall -9 *steam*
sudo killall -9 *indows*
sudo launchctl unload /Library/LaunchDaemons/com.zerotier.one.plist
sleep 2
sudo launchctl load /Library/LaunchDaemons/com.zerotier.one.plist
