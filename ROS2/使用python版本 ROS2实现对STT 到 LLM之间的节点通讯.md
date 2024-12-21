# 使用python版本 ROS2实现对STT 到 LLM之间的节点通讯

## 当前完成状态：

​	实现音频驱动，等待整合入python中；实现stt ；实现deep_speech；完成ROS2安装和实例编译，python节点的创建，话题的创建（发布者和订阅者）,实现添加stt作为ros2节点，实现双节点通信，注意print输出因为缓冲区可能延时，通过手动刷新或者禁用缓冲区实现实时刷新。实现正则表达对python脚本的提取，执行

## 下一步计划：

​	将ai生成的文本传递进入子线程执行

## 讯飞STT api使用配置

**注意使用的websocket模组名称为websocket-client**

### 实现步骤：

	#### 一、流式实现音频采集

#### 二、将采集到的音频流式传递到讯飞服务端



## ROS2节点的创建

## 一、环境配置

1. 确保您的语言环境支持`UTF-8`。如果您处于最小环境（例如 docker 容器），语言环境可能像 一样最小`POSIX`。我们使用以下设置进行测试。但是，如果您使用其他支持 UTF-8 的语言环境，应该没问题。

   配置ubuntun编码环境：

   ```
   locale  # check for UTF-8
   
   sudo apt update && sudo apt install locales
   sudo locale-gen en_US en_US.UTF-8
   sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
   export LANG=en_US.UTF-8
   
   locale  # verify settings
   ```

   

2. 开启存储库：

   ```
   sudo apt install software-properties-common
   sudo add-apt-repository universe
   ```

3. 安装ROS2软件源：sudo apt update && sudo apt install curl gnupg lsb-release

4. 安装软件源密钥：sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

5. 添加存储了到源列表：

   ```
   echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(source /etc/os-release && echo $UBUNTU_CODENAME) main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null
   ```

6. 更新ubuntun：

   ```
   sudo apt update //因为刚刚添加了ros源，需要拉取更新源列表
   sudo apt upgrade
   ```

7. 安装ros2 iron桌面版本：

   ```
   sudo apt install ros-iron-desktop
   ```

8. 安装ROS-Base：

   ```
   sudo apt install ros-iron-ros-base
   ```

9. 安装环境，每次打开一个新终端，需要使用如下指令：

   ```
   source /opt/ros/iron/setup.bash
   ```

## 二、软件学习

1. 工作空间和功能包：

   1. 工作空间：存放项目开发相关文件的文件夹。一般包含SRC,build,install和log：

      ![image-20241209172136892](./assets/image-20241209172136892.png)

   2. 创建工作空间：

      ```
      mkdir -p ./dev_ws/src
      进入上述创建的src文件。此时我们的工程根目录为dev_ws。
      在src中拉取如下实例代码
      git clone https://gitee.com/guyuehome/ros2_21_tutorials.git
      安装下述包来适配国内网络环境,这里注意使用sudo进行设置，安装到root用户下，不然缺少权限
      sudo pip install rosdepc
      安装完成在当前终端初始化：
      sudo rosdepc init
      rosdepc update
      ```

   3. 安装依赖：

      ```
      $ sudo apt install -y python3-pip
      $ sudo pip3 install rosdepc
      $ sudo rosdepc init
      $ rosdepc update
      $ cd ..
      回到根工作空间后,安装指定ros版本的依赖
      $ rosdepc install -i --from-path src --rosdistro iron -y
      ```

   4. 编译工作空间：

      ```
      首先安装colcon rso官方提供的优化后的新的编译器
      sudo apt install python3-colcon-ros
      $ cd ~/dev_ws/
      $ colcon build
      ```

   5. 编译完成，设置执行使用的环境变量：

      ```
      $ source install/local_setup.sh # 仅在当前终端生效
      $ echo " source ~/dev_ws/install/local_setup.sh" >> ~/.bashrc # 所有终端均生效，此句慎用
      ```

   6. 功能包创建：

      ```
      进入src文件夹，使用如下指令可以创建不同类型语言的功能包，这里我们下面使用python的
      $ ros2 pkg create --build-type ament_cmake learning_pkg_c               # C++
      $ ros2 pkg create --build-type ament_python learning_pkg_python # Python
      ```

2. Python节点的的创建：

   1. 节点的创建有两处需要设置，一处自然是在python脚本中调用ros2的相关接口实现，另一个是，将写好的简本的入口函数注册到setup.py脚本中，实现对节点的添加。具体的修改点：

   ```python
   entry_points={
           'console_scripts': [
            'node_helloworld       = learning_node.node_helloworld:main',
            'node_helloworld_class = learning_node.node_helloworld_class:main',
            'node_object            = learning_node.node_object:main',
            'node_object_webcam     = learning_node.node_object_webcam:main',
           ],
       },
   #其中learning_node为对应节点脚本存在的地方，node_helloworld为对应的节点脚本名称,":"后是节点的入口函数
   ```

   2. 节点的声明周期：

      ![image-20241209183857715](./assets/image-20241209183857715.png)







## 三、进阶之路：

### 1、如何让AI生成的python脚本自动的在本地执行

这里关注两个问题，即对AI生成的内容过滤，只拿需要的python脚本内容；二就是调用本地资源实现脚本执行

