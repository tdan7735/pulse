#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
export PATH="$HOME/.blood/bin:$PATH"
mkdir -p build
(cd usage && blood test && blood check && blood lint && blood build usage --emit staticlib --emit-header ../build/pulse.h -o ../build/libusage.a)
swiftc -D SPIKE -import-objc-header build/pulse.h App/Pulse.swift spikes/001-pulse/Snapshot.swift build/libusage.a -o build/PulseDemo
snapshot=$(python3 spikes/001-pulse/snapshot.py)
IFS=$'\n'
exec build/PulseDemo $snapshot
