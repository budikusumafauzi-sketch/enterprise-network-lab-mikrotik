# 2026-07-09 08:22:38 by RouterOS 7.21.4
# system id = j443K/LoBaI
#
/interface bridge
add name=bridge-LAN
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-WAN
set [ find default-name=ether2 ] disable-running-check=no name=ether2-LAN
set [ find default-name=ether3 ] disable-running-check=no name=ether3-VPN
set [ find default-name=ether4 ] disable-running-check=no name=ether4-MONITOR
/interface wireguard
add listen-port=51820 mtu=1420 name=wg-br1
add listen-port=51821 mtu=1420 name=wg-br2
/interface list
add name=WAN
add name=LAN
/ip pool
add name=dhcp_pool0 ranges=\
    192.168.56.1-192.168.56.100,192.168.56.102-192.168.56.254
add name=LAN-POOL ranges=192.168.10.100-192.168.10.200
add name=dhcp_pool2 ranges=192.168.10.2-192.168.10.254
/routing id
add id=1.1.1.1 name=HQ-ID
/routing ospf instance
add name=ospf-instance router-id=HQ-ID
/routing ospf area
add disabled=no instance=ospf-instance name=backbone
/interface bridge port
add bridge=bridge-LAN interface=ether2-LAN
/ip neighbor discovery-settings
set discover-interface-list=LAN
/interface list member
add interface=ether1-WAN list=WAN
add interface=bridge-LAN list=LAN
/interface wireguard peers
add allowed-address=172.16.1.2/32,192.168.20.0/24 endpoint-address=\
    10.255.255.2 endpoint-port=51822 interface=wg-br1 name=peer7 \
    persistent-keepalive=25s public-key=\
    "XxaMd9CaZnPrz4UBnOD5BVfL5mseK04fK3dWXjwuHkM="
add allowed-address=172.16.2.2/32,192.168.30.0/24 endpoint-address=\
    10.255.255.3 endpoint-port=51823 interface=wg-br2 name=peer8 \
    persistent-keepalive=25s public-key=\
    "zMRhNs500kdq2xGoUiXlO2C+xwn9W+j3IyMXSyb/USw="
/ip address
add address=192.168.10.1/24 comment=LAN-Gateway interface=bridge-LAN network=\
    192.168.10.0
add address=10.255.255.1/24 interface=ether3-VPN network=10.255.255.0
add address=172.16.1.1/30 interface=wg-br1 network=172.16.1.0
add address=172.16.2.1/30 interface=wg-br2 network=172.16.2.0
/ip dhcp-client
add interface=ether1-WAN
/ip dhcp-server
add address-pool=dhcp_pool0 interface=ether1-WAN name=dhcp1
add address-pool=LAN-POOL interface=bridge-LAN name=dhcp2
/ip dhcp-server network
add address=192.168.10.0/24 dns-server=8.8.8.8 gateway=192.168.10.1
add address=192.168.56.0/24 dns-none=yes gateway=192.168.56.101
/ip dns
set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1,8.8.4.4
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
/ip route
add comment="Route to BR1" dst-address=192.168.20.0/24 gateway=10.255.255.2
add comment="Route to BR2" dst-address=192.168.30.0/24 gateway=10.255.255.3
add comment="Route to BR1" dst-address=192.168.20.0/24 gateway=10.255.255.2
add comment="Route to BR2" dst-address=192.168.30.0/24 gateway=10.255.255.3
/ip service
set ssh address=192.168.10.0/24
set winbox address=192.168.10.0/24
/routing ospf interface-template
add area=backbone disabled=no networks=172.16.1.0/30
add area=backbone disabled=no networks=172.16.2.0/30
add area=backbone disabled=no networks=192.168.10.0/24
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
