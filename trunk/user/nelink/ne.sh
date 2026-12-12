#!/bin/sh

nelink_enable=$(nvram get nelink_enable)
nelink_keyg=$(nvram get nelink_keyg)
echo $nelink_keyg
nelink_ip=$(nvram get nelink_ip)
echo $nelink_ip
nelink_inlan1=$(nvram get nelink_inlan1)
echo $nelink_inlan1
nelink_xuip1=$(nvram get nelink_xuip1)
echo $nelink_xuip1
lan_ipaddr=$(nvram get lan_ipaddr) 
echo $lan_ipaddr
nelink_log=$(nvram get nelink_log)
echo $nelink_log
nelink_log2=$(nvram get nelink_log2)
echo $nelink_log2
nelink_log3=$(nvram get nelink_log3)
echo $nelink_log3

start_ne() {
if [ -f "/tmp/netlink" ] ; then
   echo "文件已存在：hxsdwan，跳过下载。"  
else
 echo "文件不存在，开始下载..."
curl -o "/tmp/netlink" --connect-timeout 10 --retry 3 $nelink_log3
chmod +x /tmp/netlink
fi
iptables -D INPUT -i nehxkj -j ACCEPT 2>/dev/null
iptables -D FORWARD -i nehxkj -o nehxkj -j ACCEPT 2>/dev/null
iptables -D FORWARD -i nehxkj -j ACCEPT 2>/dev/null
iptables -t nat -D POSTROUTING -o nehxkj -j MASQUERADE 2>/dev/null
killall netlink
killall -9 netlink
sleep 5
#清除netink的虚拟网卡
ifconfig nehxkj down && ip tuntap del nehxkj mode tun

/tmp/netlink --tun-name nehxkj  -g $nelink_keyg -l 10.26.2.$nelink_ip/24 -p $nelink_log --api-addr $lan_ipaddr:23336 >/tmp/nelink.log 2>&1	&
sleep 4

route add -net $nelink_inlan1/24 gw $nelink_xuip1
$nelink_log
$nelink_log2

if [ ! -z "`pidof netlink`" ] ; then
logger -t "netlink" "启动成功"
#放行netlink防火墙
iptables -I INPUT -i nehxkj -j ACCEPT
iptables -I FORWARD -i nehxkj -o nehxkj -j ACCEPT
iptables -I FORWARD -i nehxkj -j ACCEPT
iptables -t nat -I POSTROUTING -o nehxkj -j MASQUERADE

  routenum=`nvram get nelink_routenum_x`
	for r in $(seq 1 $routenum)
	do
		i=`expr $r - 1`
		nelink_route=`nvram get nelink_route_x$i`
		nelink_ip=`nvram get nelink_ip_x$i`
		if [ "$1" = "add" ]; then
			if [ $nelink_name -ne 0 ]; then
		route add -net $nelink_route gw $nelink_ip
		echo "$n2n"
		fi
	else
		route add -net $nelink_route gw $nelink_ip
	fi
	done
#开启arp
ifconfig nehxkj arp
else
logger -t "netlink" "启动失败"
fi

}

stop_ne() {

#关闭nehxkj的防火墙
iptables -D INPUT -i nehxkj -j ACCEPT 2>/dev/null
iptables -D FORWARD -i nehxkj -o nehxkj -j ACCEPT 2>/dev/null
iptables -D FORWARD -i nehxkj -j ACCEPT 2>/dev/null
iptables -t nat -D POSTROUTING -o nehxkj -j MASQUERADE 2>/dev/null
killall netlink
killall -9 netlink
sleep 3
#清除nelink的虚拟网卡
ifconfig nehxkj down && ip tuntap del nehxkj mode tun

}

case $1 in
start)
	start_ne &
	;;
stop)
	stop_ne &
	;;
restart)
	stop_ne
	start_ne &
	;;
*)
	echo "check"
	#exit 0
	;;
esac
