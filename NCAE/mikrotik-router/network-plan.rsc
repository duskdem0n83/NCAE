# Example RouterOS script — paste in terminal after CHR install.
# Edit interface names if VirtualBox shows different names (use /interface print).

/interface ethernet
# set comment on LAN/WAN as needed

/ip address
add address=192.168.88.1/24 interface=ether2 comment=lab-lan

/ip pool
add name=lab-dhcp ranges=192.168.88.100-192.168.88.150

/ip dhcp-server
add address-pool=lab-dhcp interface=ether2 name=dhcp-lab disabled=no

/ip dhcp-server network
add address=192.168.88.0/24 gateway=192.168.88.1 dns-server=192.168.88.20

/ip dns
set allow-remote-requests=yes servers=192.168.88.20

# Optional: masquerade lab subnet to NAT interface (ether1) if WAN exists
# /ip firewall nat
# add chain=srcnat out-interface=ether1 action=masquerade
