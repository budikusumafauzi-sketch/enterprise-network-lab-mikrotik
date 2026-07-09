# 2026-07-09 13:25:16 by RouterOS 7.21.4
# system id = 45tgjOPt3cB
#
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no name=ether1-MGMT
set [ find default-name=ether2 ] disable-running-check=no name=ether2-VPN
set [ find default-name=ether3 ] disable-running-check=no name=ether3-LAN
/interface wireguard
add listen-port=51822 mtu=1420 name=wg-hq
/ip pool
add name=pool1 ranges=192.168.20.100-192.168.20.200
/routing id
add id=2.2.2.2 name=BR1-ID
/routing ospf instance
add name=ospf-instance router-id=BR1-ID
/routing ospf area
add instance=ospf-instance name=backbone
/interface wireguard peers
add allowed-address=172.16.1.1/32,192.168.10.0/24 endpoint-address=\
    10.255.255.1 endpoint-port=51820 interface=wg-hq name=peer3 \
    persistent-keepalive=25s public-key=\
    "wR6LvsJwsMf6PivDtwWXWjJj1KYCKxLS29irEUQYTHQ="
/ip address
add address=192.168.56.11/24 interface=ether1-MGMT network=192.168.56.0
add address=10.255.255.2/24 interface=ether2-VPN network=10.255.255.0
add address=192.168.20.1/24 interface=ether3-LAN network=192.168.20.0
add address=172.16.1.2/30 interface=wg-hq network=172.16.1.0
/ip dhcp-client
add interface=ether1-MGMT
/ip dns
set allow-remote-requests=yes servers=8.8.8.8
/ip route
add comment="Default Route to HQ" dst-address=0.0.0.0/0 gateway=10.255.255.1
add comment="Route to BR1" dst-address=192.168.20.0/24 gateway=10.255.255.2
add comment="Route to BR2" dst-address=192.168.30.0/24 gateway=10.255.255.3
add comment="Route to HQ" dst-address=192.168.10.0/24 gateway=10.255.255.1
add comment="Route to BR2 via HQ" dst-address=192.168.30.0/24 gateway=\
    10.255.255.1
/routing ospf interface-template
add area=backbone networks=172.16.1.0/30
add area=backbone networks=192.168.20.0/24
/system identity
set name=CHR-BR1
