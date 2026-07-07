# 2026-07-07 07:47:32 by RouterOS 7.21.4
# system id = j443K/LoBaI
#
/interface bridge
add name=bridge-LAN
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-WAN
set [ find default-name=ether2 ] disable-running-check=no name=ether2-LAN
set [ find default-name=ether3 ] disable-running-check=no name=ether3-VPN
set [ find default-name=ether4 ] disable-running-check=no name=ether4-MONITOR
/interface list
add name=WAN
add name=LAN
/ip pool
add name=dhcp_pool0 ranges=\
    192.168.56.1-192.168.56.100,192.168.56.102-192.168.56.254
add name=LAN-POOL ranges=192.168.10.100-192.168.10.200
add name=dhcp_pool2 ranges=192.168.10.2-192.168.10.254
/interface bridge port
add bridge=bridge-LAN interface=ether2-LAN
/interface list member
add interface=ether1-WAN list=WAN
add interface=bridge-LAN list=LAN
/ip address
add address=192.168.13.3 interface=lo network=192.168.13.3
add address=192.168.10.1/24 comment=LAN-Gateway interface=bridge-LAN network=\
    192.168.10.0
/ip dhcp-client
add interface=ether1-WAN
/ip dhcp-server
add address-pool=dhcp_pool0 interface=ether1-WAN name=dhcp1
add address-pool=LAN-POOL interface=bridge-LAN name=dhcp2
/ip dhcp-server network
add address=192.168.10.0/24 dns-server=8.8.8.8 gateway=192.168.10.1
add address=192.168.56.0/24 dns-none=yes gateway=192.168.56.101
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1
/ip firewall filter
add action=accept chain=input comment="Allow Established and Related" \
    connection-state=established,related
add action=drop chain=input comment="Drop Invalid Packets" connection-state=\
    invalid
add action=accept chain=input comment="Allow ICMP" protocol=icmp
add action=accept chain=input comment="Allow Management from LAN" \
    in-interface-list=LAN
add action=drop chain=input comment="Drop Access from WAN" in-interface-list=\
    WAN
/ip firewall nat
add action=masquerade chain=srcnat out-interface=ether1-WAN
/ip service
set ssh address=192.168.10.0/24
set winbox address=192.168.10.0/24
/system identity
set name=CHR-HQ
/system logging
add topics=critical
add topics=error
add topics=warning
add topics=firewall
/system note
set note="\
    \n\
    \n==============================================================\
    \n\
    \n               NETWORK ENGINEERING TERMINAL\
    \n\
    \n==============================================================\
    \n\
    \n\
    \n\
    \nHostname       : CHR-LAB\
    \n\
    \nPlatform       : MikroTik RouterOS v7.21.4\
    \n\
    \nManaged By     : Fauzi Budikusuma\
    \n\
    \nPrivilege      : Full Administrator\
    \n\
    \n\
    \n\
    \nAll administrative actions are monitored.\
    \n\
    \nDisconnect immediately if you are not an authorized user.\
    \n\
    \n\
    \n\
    \n=============================================================="
/system ntp client
set enabled=yes
/system ntp client servers
add address=id.pool.ntp.org
add address=time.google.com
/system scheduler
add interval=1d name=Daily-Check on-event="Daily Scheduler Running" policy=\
    ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon \
    start-date=2026-07-07 start-time=00:00:00
