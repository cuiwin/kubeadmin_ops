#!/bin/bash

#颜色 35紫色
ECHO_COLOR=35

# 打印颜色
function diyecho(){
	echo -e "\033[0;$2m$1 \033[0m"
}

function usage(){
    case $1 in
        etcd)
            diyecho "安装:\n start_job.sh etcd install"  $ECHO_COLOR
        ;;
        install)
            diyecho "安装集群:\n start_job.sh install <mode>\n"  $ECHO_COLOR
            diyecho "模式:\n"  $ECHO_COLOR
            diyecho "  single  -- 单节点初始化"  $ECHO_COLOR
            diyecho "  ha1     -- HA高可用 (stacked etcd)"  $ECHO_COLOR
            diyecho "  ha2     -- HA高可用 (external etcd)"  $ECHO_COLOR
        ;;
        add-node)
            diyecho "添加新节点:\n start_job.sh add-node [node_ip]\n"  $ECHO_COLOR
            diyecho "示例:\n"  $ECHO_COLOR
            diyecho "  start_job.sh add-node              -- 添加所有新节点"  $ECHO_COLOR
            diyecho "  start_job.sh add-node 192.168.1.100 -- 添加指定节点"  $ECHO_COLOR
        ;;
        reset)
            diyecho "重置:\n start_job.sh reset"  $ECHO_COLOR
        ;;
        *)
            diyecho "作用:\n kubernetes部署 \n"  $ECHO_COLOR
            diyecho "用法:\n start_job.sh  [选项] ... [参数] ...\n\n选项列表:"  $ECHO_COLOR
            diyecho "install <mode>  -- 安装集群: single|ha1|ha2"  $ECHO_COLOR
            diyecho "add-node [ip]    -- 添加新节点到集群"  $ECHO_COLOR
            diyecho "etcd install     -- 安装etcd"  $ECHO_COLOR
            diyecho "reset            -- 重置集群"  $ECHO_COLOR
        esac
}

case $1 in
  etcd)
      case $2 in
      install)
          ansible-playbook -i inventory/hosts.ini  tasks/task-etcd.yaml
      ;;
      *)
       usage etcd
       exit 1
     ;;
     esac
  ;;
  install)
      case $2 in
      single)
          ansible-playbook -i inventory/hosts.ini tasks/task-single-init.yaml
      ;;
      ha1)
          ansible-playbook -i inventory/hosts.ini tasks/task-ha-init-mode1.yaml
      ;;
      ha2)
          ansible-playbook -i inventory/hosts.ini tasks/task-ha-init-mode2-binetcd.yaml
      ;;
      *)
       usage install
       exit 1
     ;;
     esac
  ;;
  add-node)
      if [ -z "$2" ]; then
          ansible-playbook -i inventory/hosts.ini tasks/task-add-node.yaml
      else
          ansible-playbook -i inventory/hosts.ini tasks/task-add-node.yaml --limit $2
      fi
  ;;
  reset)
    ansible-playbook -i inventory/hosts.ini tasks/task-reset.yaml
  ;;
  *)
    usage
    exit 1
  ;;
esac