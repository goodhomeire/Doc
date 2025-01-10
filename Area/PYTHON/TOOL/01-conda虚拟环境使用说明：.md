# 01-conda虚拟环境使用说明：

## 下文以在rk4566中安装DLTN虚拟环境为例

### 1. 下载Miniconda

首先，下载适用于3566架构的Miniconda安装脚本。3566通常指ARM架构，因此需下载ARM版本的Miniconda。

bash

复制

```
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-aarch64.sh
```

### 2. 安装Miniconda

运行下载的脚本进行安装：

bash

复制

```
bash Miniconda3-latest-Linux-aarch64.sh
```

按提示完成安装，通常需要同意许可协议并选择安装路径。

### 3. 初始化Miniconda

安装完成后，初始化Miniconda以便在shell中使用：

bash

复制

```
source ~/.bashrc
```

### 4. 创建和管理环境

使用Miniconda创建和管理Python环境：

- **创建环境**：

  bash

  复制

  ```
  conda create -n myenv python=3.8
  ```

- **激活环境**：

  bash

  复制

  ```
  y
  ```

- **安装包**：

  bash

  复制

  ```
  conda install numpy
  ```

- **退出环境**：

  bash

  复制

  ```
  conda deactivate
  ```

### 5. 相关指令

在使用conda中会使用到的指令

- 列出所有虚拟环境

   bash

  复制

  ```
  conda env list
  ```

- 逐个删除不需要的环境：

  ```
  conda remove --name 环境名称 --all
  ```