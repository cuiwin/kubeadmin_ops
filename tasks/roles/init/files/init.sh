#!/usr/bin/bash

red_col="\e[1;31m"
green_col="\e[1;32m"
blue_col="\e[1;34m"
reset_col="\e[0m"
yellow_col='\E[1;33m'


sed -ri 's/^[ \t]*#[ \t]*UseDNS.*yes/UseDNS no/' /etc/ssh/sshd_config
sed -ri 's/^[ \t]*GSSAPIAuthentication.*/GSSAPIAuthentication no/' /etc/ssh/sshd_config
systemctl restart sshd



echo -e "$blue_col检查内核版本$reset_col"
need_kernel="4.18"
fact_kernel=`uname  -r |awk -F"." '{print $1"."$2}'`
fact_kernel1=`uname  -r |awk -F"." '{print $1"."$2}'`
zhu=`uname  -r |awk -F"." '{print $1}'`
ci=`uname  -r |awk -F"." '{print $2}'`
if [ "$fact_kernel" == "$need_kernel" ];then
	echo -e "$green_col     内核版本$fack_kernel1,符合大版本$need_kernel的要求 $reset_col"
elif [ $zhu -le 4 -a $ci -lt 18 ];then
	echo -e "$red_col     内核大版本是$fact_kernel，小于$need_kernel,需要升级内核 $reset_col"
fi

echo -e "$blue_col检查操作系统版本$reset_col"
need_version="CentOS Linux release 7.5.1804"
need_version1="CentOS Linux release 7.4"
need_version2="CentOS Linux release 7.5"
need_version3="CentOS Linux release 7.6"
fact_version=`cat /etc/redhat-release |awk '{print $1,$2,$3,$4}'`
fact_version1=`cat /etc/redhat-release |awk -F"." '{print $1"."$2}'`
if [ "$fact_version" == "$need_version" ];then
        echo -e "$green_col     操作系统版本完全符合$need_version $reset_col"
elif [ "$fact_version1" == "$need_version1" -o "$fact_version1" == "$need_version2" -o "$fact_version1" == "$need_version3" ];then
	echo -e "$green_col     操作系统版本是$fact_version1,符合大版本$need_version1,$need_version2,$need_version3的要求 $reset_col"
else
	echo -e "$red_col     操作系统版本是$fact_version，不符合$need_version要求,需要单独执行升级内核操作$reset_col"
fi

echo -e "$blue_col检查根分区的大小$reset_col"
gen_size=`df -Th |grep /$ |awk '{print $3}' |awk -F"G" '{print $1}'`
if [ "$gen_size" -lt 48 ];then
        echo -e "$red_col     根分区的空间是$gen_size，不足50G$reset_col"
else
	echo -e "$green_col     根分区的空间是$gen_size，满足要求$reset_col"
fi

echo -e "$blue_col检查selinux并关闭$reset_col"
value=`getenforce`
if [ "$value" == "Disabled" ];then
	echo -e "$green_col     selinux已关闭$reset_col"
else
	echo -e "$red_col     selinux未关闭，将为您关闭selinux$reset_col"
	setenforce 0
	sed -ri 's/SELINUX=enforcing/SELINUX=disabled/' /etc/selinux/config
	sed -ri 's/SELINUX=permissive/SELINUX=disabled/' /etc/selinux/config
fi

echo -e "$blue_col检查时区$reset_col"
time_zone=`timedatectl |grep "Time zone" |awk '{print $3}'`
if [ "$time_zone" == "Asia/Shanghai" ];then
	echo -e "$green_col     时区是Asia/Shanghai，符合要求 $reset_col"
else
	echo -e "$red_col     时区是$time_zone，将为您设置为Asia/Shanghai $reset_col"
	timedatectl set-timezone Asia/Shanghai
fi

echo -e "$blue_col检查mtu值$reset_col"
need_mtu=1500
fact_mtu=`ip a |grep "^2:" |awk -F"mtu " '{print $2}' |awk '{print $1}'`
if [ "$fact_mtu" -eq "$need_mtu" ];then
	echo -e "$green_col     mtu值是1500,符合要求 $reset_col"
else
        echo -e "$red_col      mtu值不是1500,而是$fact_mtu,请注意 $reset_col"
fi


#echo -e "$blue_col检查字符集$reset_col"
#if [ "$LANG" == "zh_CN.utf8" ];then
#	echo -e "$green_col     字符集是zh_CN.utf8，符合要求 $reset_col"
#else
#	echo -e "$red_col     字符集是$LANG，自动为您设置为zh_CN.utf8$reset_col"
#	export LANG=zh_CN.utf8
#	echo "LANG=zh_CN.utf8" > /etc/locale.conf
#	echo "LANG=zh_CN.utf8" > /etc/profile.d/locale.sh
#fi

echo -e "$blue_col检查物理地址的网段$reset_col"
ip_net=`ip a |grep -A2 "^2:" |grep 'inet ' |awk '{print $2}' |awk -F"." '{print $1"."$2}'`
if [ "$ip_net" == "172.23" -o "$ip_net" == "172.17" -o "$ip_net" == "10.96" -o "$ip_net" == "169.254" ]
then
	echo -e "$red_col     物理地址网段是$ip_net,请确保没有占用172.23、172.17、10.96和169.254网段$reset_col"
	ip_net1=${ip_net%.*}
	if [ "$ip_net1" == "127" ];then
		echo -e "$red_col     物理地址网段是127开头的,此网段是回环接口的特殊地址，不可使用$reset_col"
	fi
else
	echo -e "$green_col     物理地址网段是$ip_net,符合要求$reset_col"
fi

echo -e "$blue_col检查文件描述符个数$reset_col"
fd_num=`ulimit -n`
if [ $fd_num -lt 65535 ];then
	echo -e "$red_col     文件描述符个数为$fd_num，不合符要求，自动为您修改$reset_col"
	ulimit -n 65535
	if ! egrep 'hard +nofile' /etc/security/limits.conf &>/dev/null
	then
		sed -ri '$a * hard nofile 65535' /etc/security/limits.conf
	else
		sed -ri 's/.*hard nofile.*/* hard nofile 65535/' /etc/security/limits.conf
	fi
	if ! egrep 'soft +nofile' /etc/security/limits.conf &>/dev/null
	then
		sed -ri '$a * soft nofile 65535' /etc/security/limits.conf
	else
		sed -ri 's/.*soft nofile.*/\* soft nofile 65535/' /etc/security/limits.conf
	fi
	
else
	echo -e "$green_col     文件描述符个数为$fd_num，符合要求$reset_col"
fi

echo -e "$blue_col检查主机是否能连外网$reset_col"
if ! ping -c2 www.baidu.com &>/dev/null
then
	echo -e "$red_col     请确保平台安装期间可以联网，安装完成之后可以根据需求关闭外网$reset_col"
else
	echo -e "$green_col     主机可以连外网，符合要求$reset_col"
fi

echo -e "$blue_col检查主机是否存在unzip命令$reset_col"
if ! rpm -q unzip &>/dev/null
then
        echo -e "$red_col     检查到主机上不存在unzip命令，尝试安装$reset_col"
	yum -y install unzip &>/dev/null && echo -e "$green_col     unzip命令安装成功$reset_col" || echo -e "$red_col     unzip命令安装失败，请手动安装$reset_col"
else
        echo -e "$green_col     unzip命令存在，符合要求$reset_col"
fi


echo -e "$blue_col检查firewalld防火墙$reset_col"
if systemctl status firewalld &>/dev/null
then
	echo -e "$red_col     关闭防火墙$reset_col"
	systemctl stop firewalld
	systemctl disable firewalld
else
	echo -e "$green_col     防火墙已关闭，符合要求$reset_col"
fi

echo -e "$blue_col检查swap交换分区 $reset_col"
swap_size=`free -m |awk '/^Swap/{print $2}'`
if [ $swap_size -eq 0 ];then
	echo -e "$green_col     swap交换分区是关闭的状态，符合要求$reset_col"
else
	echo -e "$green_col     swap交换分区是开启的状态，自动为您关闭$reset_col"
	swapoff -a
	sed -ri '/swap/d' /etc/fstab

fi

echo -e "$blue_col检查cpu个数 $reset_col"
cpu_num=`lscpu |grep ^'CPU(s):' |awk '{print $2}'`
if [ $cpu_num -lt 8 ];then
	echo -e "$red_col       CPU个数为$cpu_num,太低$reset_col"
else
	echo -e "$green_col     CPU个数为$cpu_num,请根据部署方案规划CPU资源$reset_col"
fi

echo -e "$blue_col检查内存大小 $reset_col"
mem_size=`free -m |awk '/^Mem/{print $2}'`
if [ $mem_size -lt 15000 ];then
        echo -e "$red_col       内存大小为$mem_size,太低$reset_col"
else
        echo -e "$green_col     内存大小为$mem_size,请根据部署方案规划内存资源$reset_col"
fi




echo -e "$blue_col检查/etc/passwd和/etc/group文件属性$reset_col"
for name in /etc/passwd /etc/group
do
	i=`lsattr $name |awk '{print $1}'`
	if [ "$i" == "-------------e--" -o "$i" == "----------------" ];then
		echo -e "$green_col     $name文件属性符合要求$reset_col"
	else
		echo -e "$red_col       $name文件属性不符合要求,为您去掉文件属性$reset_col"
		chattr -i /etc/passwd /etc/group
		chattr -a /etc/passwd /etc/group
	fi

done

echo -e "$blue_col检查root用户的umask值$reset_col"
if [ `umask` -eq 0022 ];then
	echo -e "$green_col     root的umask值是0022，符合要求$reset_col"
else
	echo -e "$red_col     root的umask值不是0022，直接为您修改$reset_col"
	umask 0022
	line_num=`grep -n 'umask' /etc/profile |tail -1 |awk -F":" '{print $1}'`
	line_value=`grep -n 'umask' /etc/profile |tail -1 |awk -F":" '{print $2}' |awk '{print $2}'`
	sed -ri "$line_num s/$line_value/022/" /etc/profile
fi

echo -e "$blue_col检查python版本$reset_col"
var=`python -V 2>&1 |awk -F"." '{print $1"."$2}'`
var1=`python -V 2>&1`
if [ "$var" == "Python 2.7" ];then
	echo -e "$green_col     python的版本是2.7，符合要求$reset_col"
else
	echo -e "$red_col     python的版本$var1，不符合要求$reset_col"
fi

echo -e "$blue_col检查openssl版本$reset_col"
ssh_var=`ssh -V 2>&1 |awk -F", " '{print $1}' |awk -F"_" '{print $2}'`
ssh_var1=`python -V 2>&1`
if [ "$ssh_var" == "7.4p1" ];then
	echo -e "$green_col     openssl的版本是7.4p1，符合要求$reset_col"
else
	echo -e "$red_col     openssl的版本$ssh_var1，不符合要求，可能导致安装器添加主机失败！$reset_col"
fi


function checklocalhost(){
echo -e "$blue_col检查本机是否支持127.0.0.1:port的方式访问自身服务，请稍等 $reset_col"
if ss -anlt |awk '{print $4}' |awk -F":" '{print $NF}' |sort |uniq |grep -w 80 &>/dev/null
then
	curl -I http://127.0.0.1:80 &>/dev/null
	if [ $? -ne 0 ];then
		echo -e "$red_col     curl -I http://127.0.0.1:80命令未执行成功，请确认本机是否支持127.0.0.1:port的方式访问自身服务$reset_col"
	else
		echo -e "$green_col     本机支持127.0.0.1:port的方式访问自身服务，符合要求$reset_col"
	fi
	systemctl stop httpd &>/dev/null
	yum -y remove httpd &>/dev/null
else
	if yum -y install httpd &>/dev/null 
	then
		systemctl start httpd 
		curl -I http://127.0.0.1:80 &>/dev/null
	        if [ $? -ne 0 ];then
        	        echo -e "$red_col     curl -I http://127.0.0.1:80命令未执行成功，请确认本机是否支持127.0.0.1:port的方式访问自身服务$reset_col"
        	else
                	echo -e "$green_col     本机支持127.0.0.1:port的方式访问自身服务，符合要求$reset_col"
        	fi
		systemctl stop httpd 
		yum -y remove httpd &>/dev/null
	else
		echo -e "$red_col     无法确认机是否支持127.0.0.1:port的方式访问自身服务，请自行检查$reset_col"
	fi
fi
}
checklocalhost
data_size() {
	echo -e "$blue_col检查数据盘大小$reset_col"
	if echo $disk_size |grep T$ &>/dev/null
	then
		echo -e "$green_col     数据盘的大小为$disk_size,符合要求$reset_col"
	elif echo $disk_size |grep M$ &>/dev/null
	then
		echo -e "$red_col       数据盘的大小为$disk_size,严重不符合要求$reset_col"
	elif echo $disk_size |grep G$ &>/dev/null
	then
		size=`echo $disk_size |grep G$ |awk -F"G" '{print $1}' |awk -F"." '{print $1}'`
		if [ $size -lt 200 ];then
			echo -e "$red_col       数据盘的大小为$disk_size,不符合要求$reset_col"
		else
			echo -e "$green_col     数据盘的大小为$disk_size,符合要求$reset_col"
		fi
	else
		echo -e "$red_col       未获取到数据盘的大小$reset_col"
	fi
}
lvm_mount() {
	echo -e "$blue_col将数据盘格式化并挂载到/data $reset_col"
	lvchange -ay /dev/vg_data/lv_data &> /dev/null	
	if [ -e /dev/vg_data/lv_data ];then
		mkdir -p /data
		mkfs.xfs -f /dev/vg_data/lv_data
		UUID=`blkid /dev/vg_data/lv_data |awk '{print $2}' |sed -r 's/"//g'`
		if ! awk '{print $2}'  /etc/fstab  |grep -E "^/data$|^/data/$" &>/dev/null
		then
			echo "$UUID /data xfs defaults 0 0" >> /etc/fstab 
			mount -a
		fi
	else
		echo -e  "$red_col没有发现对应的lvm $reset_col"
	fi
}
make_lvm() {
	echo -e "$blue_col检查数据盘是否以逻辑卷形式挂载$reset_col"
	if df -Th |egrep  '^/dev/mapper/.*/data$' &>/dev/null
	then
		echo -e "$green_col     数据盘已做成lvm,并挂载到/data,符合要求$reset_col"
	elif df -Th |grep /data$ &>/dev/null
	then
		echo -e "$red_col      数据盘已挂载到/data，但未做成lvm,建议做成lvm $reset_col"
	else
		echo -e "$red_col     数据盘未挂载到/data，做其他检查，请稍等$reset_col"
	
		if  rpm -q lvm2 &>/dev/null
		then
			vg_name=`pvs |grep $disk |awk '{print $2}'`
			if [ -z "$vg_name" ];then
				echo -e "$red_col     数据盘未做成pv,为您制作并挂载到/data $reset_col"
				pvcreate -f $disk && vgcreate vg_data $disk && lvcreate -l 100%FREE -n lv_data vg_data
	                        lvm_mount
			else
				lvm_num=`vgs |grep $vg_name |awk '{print $3}'`
				if [ -z "$lvm_num" ];then
					echo -e "$red_col     数据盘中有pv，无vg和lvm，请制作vg和lvm后将其永久挂载到/data $reset_col"
				else	
					if [ $lvm_num -gt 0 ];then
						echo -e "$red_col     数据盘中有lvm，请确认后将其永久挂载到/data $reset_col"
					else
						echo -e "$red_col     数据盘中有vg，但无lvm，请制作后将其永久挂载到/data $reset_col"
					fi
				fi
			fi
		else
			yum makecache &>/dev/null && yum -y install lvm2 &>/dev/null
			if [ $? -ne 0 ];then
				echo -e "$red_col 无法使用yum安装lvm2，即将使用分区形式进行磁盘的挂载$reset_col"		
                                formated_disk="${disk}1"
                                fdisk_mkfs2ext4 &> /dev/null
                                 mount ${formated_disk} ${mount_dir}
                                 cp /etc/fstab /tmp/fstab.bak && echo "${formated_disk} ${mount_dir} ext4    defaults 0 0" >> /etc/fstab
                                 mkdir -p /data &> /dev/null
                                 mount -a &> /dev/null 
				exit
			fi
			echo -en "$blue_col	自动将数据盘做成lvm，并格式化挂载到/data $reset_col"
			pvcreate -f $disk && vgcreate -f vg_data $disk && lvcreate -l 100%FREE -n lv_data vg_data
			lvm_mount
		fi
	
	fi
}

function fdisk_mkfs2ext4() {
# fdisk
fdisk ${disk} << EOF
n
p
1


w
EOF

        sleep 2

        # 更新分区表
        partprobe

        # mkfs
        mkfs.ext4 ${formated_disk}
}


check_datadisk() {
	ip=`ip a |grep 'inet ' |head -2 |tail -1 |awk '{print $2}' |awk -F/ '{print $1}'`
	export disk_name=`grep -w $ip /tmp/diskname.txt |awk '{print $2}'`
	if [ -z "$disk_name" ];then
		echo -e "$red_col     未读取到$ip主机的数据盘名，无法为您格式挂载数据盘，请在前端正确配置 $reset_col"
	else
		echo -e "$green_col     读取到$ip主机的数据盘名为$disk_name $reset_col"
		disk=/dev/$disk_name
		disk_size=`lsblk |grep $disk_name |awk '{print $4}'`
		data_size
		make_lvm
	fi
}
check_datadisk
echo -e "$blue_col检测是否存在xfs文件系统格式的数据盘挂载$reset_col"
filesystem=`df -Th |grep /data$ |awk '{print $2}'`
if [ "$filesystem" == "xfs" ];then
	echo -e "$green_col     数据盘是xfs文件系统格式，符合要求$reset_col"
else
	echo -e "$red_col     未检测到xfs文件系统格式的数据盘挂载，请确认$reset_col"
fi

mkdir -p /data
echo -e "$blue_col检测数据盘是否永久挂载$reset_col"
if ! awk '{print $2}'  /etc/fstab  |grep -E "^/data$|^/data/$" &>/dev/null	
then
	echo -e "$red_col     未检测到数据盘的永久挂载，请您永久挂载$reset_col"
else
	result=$(mount -a 2>&1)
	if [ -z "$result" ];then
		echo -e "$green_col     数据盘已永久挂载，符合要求$reset_col"
	else
		echo -e "$red_col       数据盘已永久挂载，但/etc/fstab文件中有语法错误$reset_col"	
	fi
fi


echo -e "$blue_col检查本机是否禁用了root的远程登录$reset_col"
echo -e "$blue_col如果发现脚本停留在输密码处，请直接敲三次enter，网络内定是禁用了root的远程登录，请检查$reset_col"
if egrep '^ *PermitRootLogin *no' /etc/ssh/sshd_config
then
	echo -e "$red_col       检查到本机已禁用了root的远程登录，不符合要求，为您关闭$reset_col"
	sed -ri '/^ *PermitRootLogin *no/d' /etc/ssh/sshd_config
else
	if [ ! -f ~/.ssh/id_rsa ];then
		ssh-keygen -t RSA -N '' -f ~/.ssh/id_rsa &>/dev/null
	fi
	str=`cat ~/.ssh/id_rsa.pub |awk '{print $2}'`
	touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
	if ! grep $str ~/.ssh/authorized_keys &>/dev/null
	then
		cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys
	fi
	
	if ssh 127.0.0.1 'date' &>/dev/null
	then
		echo -e "$green_col     本机可以使用root远程连接自己，符合要求$reset_col"
		echo -e "$red_col     但还是无法排除网络是否禁用了root的远程登录，请谨慎$reset_col"
	fi
fi



echo -e "$blue_col配置机器内核参数$reset_col"
cat >/etc/sysctl.conf << EOF
vm.swappiness=10

net.ipv4.neigh.default.gc_stale_time=120

net.ipv4.conf.all.rp_filter=0
net.ipv4.conf.default.rp_filter=0

net.ipv4.conf.default.arp_announce = 2
net.ipv4.conf.all.arp_announce=2
net.ipv4.conf.lo.arp_announce=2

net.ipv4.tcp_max_tw_buckets = 50000
net.ipv4.tcp_timestamps = 1
net.ipv4.tcp_tw_reuse = 1
#net.ipv4.tcp_tw_recycle = 0
net.ipv4.tcp_fin_timeout = 10
net.ipv4.ip_local_port_range = 5120 65535

net.core.netdev_max_backlog = 30000
net.core.somaxconn = 65535

net.ipv4.tcp_syncookies = 1
net.ipv4.tcp_max_syn_backlog = 262144
net.ipv4.tcp_synack_retries = 2
net.ipv4.tcp_syn_retries = 5

fs.file-max = 6815744

net.netfilter.nf_conntrack_max = 10485760
net.netfilter.nf_conntrack_buckets=655360
net.netfilter.nf_conntrack_tcp_timeout_established=300
net.nf_conntrack_max = 2621440

vm.overcommit_memory=1

net.ipv4.tcp_keepalive_time = 20
net.ipv4.tcp_keepalive_probes = 2
net.ipv4.tcp_keepalive_intvl = 5

vm.max_map_count = 262144

net.core.rmem_max=16777216
net.core.wmem_max=16777216

net.ipv4.tcp_rmem=4096 12582912 16777216
net.ipv4.tcp_wmem=4096 12582912 16777216

net.core.rps_sock_flow_entries=8192

net.ipv4.neigh.default.gc_thresh1=2048
net.ipv4.neigh.default.gc_thresh2=4096
net.ipv4.neigh.default.gc_thresh3=8192

net.ipv4.tcp_max_orphans=32768
kernel.threads-max=30058

net.ipv4.ip_forward=1

kernel.core_pattern=core

fs.inotify.max_user_instances=8192
fs.inotify.max_user_watches=524288
EOF
sysctl -p
#修改打开文件数
ulimit -HSn 655350
sed -i '/nofile/s/^\(.*\)$/#\1/g' /etc/security/limits.conf
cat >>/etc/security/limits.conf << EOF
root soft nofile 655350
root hard nofile 655350
* soft nofile 655350
* hard nofile 655350
EOF
echo -e "$green_col     内核参数配置完成$reset_col"

