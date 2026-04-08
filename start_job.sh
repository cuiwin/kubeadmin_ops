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
        reset)
            diyecho "重置:\n start_job.sh reset"  $ECHO_COLOR
        ;;
        single-init)
            diyecho "单节点初始化:\n start_job.sh single-init"  $ECHO_COLOR
        ;;
        *)
            diyecho "作用:\n kubernetes部署 \n"  $ECHO_COLOR
            diyecho "用法:\n start_job.sh  [选项] ... [参数] ...\n\n选项列表:"  $ECHO_COLOR
            diyecho "etcd          -- etcd工具"  $ECHO_COLOR
            diyecho "reset         -- 重置"  $ECHO_COLOR
            diyecho "single-init   -- 单节点初始化"  $ECHO_COLOR
        esac
}

case $1 in
  etcd)
      case $2 in
      install)
          ansible-playbook -i hosts.ini  tasks/task-etcd.yaml
      ;;
      *)
       usage etcd
       exit 1
     ;;
     esac
  ;;
  reset)
    ansible-playbook -i hosts.ini tasks/task-reset.yaml
  ;;
  single-init)
    ansible-playbook -i inventory/hosts.single.ini tasks/task-single-init.yaml
  ;;
  *)
    usage
    exit 1
  ;;
esac