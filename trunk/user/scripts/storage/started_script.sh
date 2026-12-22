#!/bin/sh

### Custom user script
### Called after router started and network is ready

### Example - load ipset modules
# modprobe ip_set
# modprobe ip_set_hash_ip
# modprobe ip_set_hash_net
# modprobe ip_set_bitmap_ip
# modprobe ip_set_list_set
# modprobe xt_set

### Increase the number of open sockets for i2p (floodfill 8192) or Tor
# ulimit -n 4096
# sysctl -w net.core.somaxconn=1024
# sysctl -w net.ipv4.tcp_max_orphans=8192

### Force enable ipv6
# sysctl -w net.ipv6.conf.all.disable_ipv6=0
# sysctl -w net.ipv6.conf.default.disable_ipv6=0
# sysctl -w net.ipv6.conf.lo.disable_ipv6=0
# sysctl -w net.ipv6.conf.all.forwarding=1

### Increases TCP packet receive buffers to 6 MB per socket.
### This improves download speed over high-speed channels and VPNs (especially WireGuard), but on a router with 128 MB RAM with a large number of simultaneous connections (torrents, Tor) it can speed up the exhaustion of RAM.
# echo 4096 131072 6291456 > /proc/sys/net/ipv4/tcp_rmem
# echo 4194304 >/proc/sys/net/core/rmem_max
# echo 212992 > /proc/sys/net/core/rmem_default

### Drop Caches
### Forcefully resets the disk cache (pagecache, dentries, inodes) to RAM immediately after booting the router.
sync && echo 3 > /proc/sys/vm/drop_caches

### Roaming assistant for mt76xx WiFi
### (for 2.4 GHz ra0 and 5 GHz rai0)
### forcibly disconnects the client from the router if its signal level has dropped below -85 dBm.
# iwpriv ra0 set KickStaRssiLow=-85
### prohibits the client from connecting to the router if its signal is weaker than -80 dBm.
# iwpriv ra0 set AssocReqRssiThres=-80
# iwpriv rai0 set KickStaRssiLow=-85
# iwpriv rai0 set AssocReqRssiThres=-80

### Solution for UPnP working in case no delicated (no WHITE) external IP adress
# echo "ext_ip=1.1.1.1" >> /etc/miniupnpd.conf && killall miniupnpd && miniupnpd -f /etc/miniupnpd.conf

### Mount SATA disk
# mdev -s