#!/usr/bin/env bash
# SY900Pro (192.168.31.201) — rebuild the CleanYourTV launcher with the current
# launcher/app/src/main/res/values/config.xml and (re)install it on the box.
#
# Usage:  ./work/build-and-install.sh
# Needs:  JDK 21 (Homebrew openjdk@21) and the Android SDK at
#         /opt/homebrew/share/android-commandlinetools (platforms;android-34, build-tools;34.0.0),
#         and ADB enabled on the box (ZNAdbSettings tile on Home after a reboot).
set -euo pipefail
cd "$(dirname "$0")/.."
export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}"
export ANDROID_HOME="${ANDROID_HOME:-/opt/homebrew/share/android-commandlinetools}"
export TV_HOST="${TV_HOST:-192.168.31.201}"
launcher/build-and-install.sh
