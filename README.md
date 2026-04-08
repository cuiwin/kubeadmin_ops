## 项目介绍
这是一个基于ansible的kubeadm部署项目，用于部署单节点和高可用的kubernetes集群。

## 必要条件
+ ansible 部署完成
+ hosts 配置完成
+ group_vars/all 配置完成
+ tools/ 目录存在
  + tools/ 目录下 containerd 安装包
+ kubeadm 镜像提前准备




## 单节点集群

###  准备信息
kubeadm 镜像提前准备

####  master部署: 
ansible-playbook -i hosts tasks/task-single-init.yaml

#### 添加新节点:
ansible-playbook -i hosts tasks/task-add-node.yaml

#### 卸载:
ansible-playbook -i hosts tasks/task-reset.yaml




## 高可用集群
使用 kubeadm 设置一个高可用的 Kubernetes 集群的两种不同方式：
+ 使用具有堆叠的控制平面节点。这种方法所需基础设施较少。etcd 成员和控制平面节点位于同一位置。
+ 使用外部集群。这种方法所需基础设施较多。控制平面的节点和 etcd 成员是分开的。


### 高可用方式一: 堆叠控制平面和etcd

三个Master

IP	            角色   操作系统	     备注
192.168.37.71	master	centos7.6	 
192.168.37.72	master	centos7.6	
192.168.37.73	master	centos7.6	

部署命令:
ansible-playbook -i hosts tasks/task-ha-init-mode1.yaml

单独添加控制节点：
ansible-playbook -i hosts tasks/task-add-control-plane.yaml

参考:
https://www.cnblogs.com/ssgeek/p/11942062.html#1%E3%80%81%E9%83%A8%E7%BD%B2%E7%8E%AF%E5%A2%83%E8%AF%B4%E6%98%8E


### 高可用方式二: 独立etcd集群

#### 外部etcd节点

使用外部 etcd 节点设置集群类似于用于堆叠 etcd 的过程， 不同之处在于你应该首先设置 etcd，并在 kubeadm 配置文件中传递 etcd 信息。

外部etcd的HA集群:

1) 二进制方式部署

ansible-playbook -i  hosts tasks/task-ha-init-mode2-binetcd.yaml

独立ca 
与kubernetes共同ca

etcd 安装和卸载:
ansible-playbook -i  hosts --tags=etcd-install tasks/etcd.yaml
ansible-playbook -i  hosts --tags=etcd-uninstall tasks/etcd.yaml

命令执行
ETCDCTL_API=3 etcdctl --cert /etc/kubernetes/pki/etcd/etcd.pem --key /etc/kubernetes/pki/etcd/etcd-key.pem --cacert /etc/kubernetes/pki/etcd/ca-etcd.pem --endpoints https://192.168.37.83:2379,https://192.168.37.84:2379,https://192.168.37.85:2379 endpoint status  -w table



检查etcd健康:
docker exec 0c4eed60d1bc etcdctl \
--cert /etc/kubernetes/pki/etcd/peer.crt \
--key /etc/kubernetes/pki/etcd/peer.key \
--cacert /etc/kubernetes/pki/etcd/ca.crt \
--endpoints https://192.168.37.83:2379,https://192.168.37.84:2379,https://192.168.37.85:2379 endpoint health --cluster


docker exec 0c4eed60d1bc etcdctl \
--cert /etc/kubernetes/pki/etcd/server.crt \
--key /etc/kubernetes/pki/etcd/server.key \
--cacert /etc/kubernetes/pki/etcd/ca.crt \
--endpoints https://192.168.37.83:2379,https://192.168.37.84:2379,https://192.168.37.85:2379 member list

参考:
https://kubernetes.io/zh/docs/setup/production-environment/tools/kubeadm/setup-ha-etcd-with-kubeadm/
https://blog.csdn.net/lswzw/article/details/109027255


1) kubeadm 单机部署               ok
2) 支持 calico 和 flannel         ok
2）高可用方式部署，两种方案         ok
3）etcd部署和操作
  增加节点，备份，恢复
3）kubeadm 升级方案
4）kubeadm 证书更换

内核参数
5) dns bind
6) 镜像仓库
7）高可用方案对比和图例
8）常用yaml文件使用


域名规划:
kube-apiserver域名:  apiserver.innerk8s.io
镜像仓库域名:        reg.innerk8s.io


部署思路：
1）基础准备，
   主机初始化,
     目前是shell的，有精力需要搞出一份playbook的
   docker安装
     目前只是一个版本
   dns,bind准备配置 
     目前单机版本 http://172.20.39.93:10000/
   镜像仓库配置   
     目前registry版本  http://172.20.39.93:8088/
     docker run -it -d -p 8088:8080 --name registry-web --link registry-srv -v /data/config.yml:/conf/config.yml:ro hyper/docker-registry-web
2）部署架构选择，高可用方式选择  
   负载均衡方式
   证书生成
   etcd安装
   控制平面安装
   网络安装
3）插件安装








问题:
1) 
报错: Unknown desc = failed pulling image \"k8s.gcr.io/pause:3.1\":
原因：kubeadm 默认部署etcd时，会默认拉取谷歌地址
解决: docker tag registry.cn-hangzhou.aliyuncs.com/google_containers/pause:3.1 k8s.gcr.io/pause:3.1


