# Ubuntun22.04安装docker 部署N8N

## 一、docker安装：

1. 预处理：

```
#安装前先卸载操作系统默认安装的docker，
sudo apt-get remove docker docker-engine docker.io containerd runc

#安装必要支持
sudo apt install apt-transport-https ca-certificates curl software-properties-common gnupg lsb-release

```

2. 安装：

```
#添加 Docker 官方 GPG key （可能国内现在访问会存在问题）
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# 阿里源（推荐使用阿里的gpg KEY）
curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg



#添加 apt 源:
#Docker官方源
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null


#阿里apt源
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://mirrors.aliyun.com/docker-ce/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null


#更新源
sudo apt update
sudo apt-get update

```

3. 安装Docker

```
#安装最新版本的Docker
sudo apt install docker-ce docker-ce-cli containerd.io
#等待安装完成

#查看Docker版本
sudo docker version

#查看Docker运行状态
sudo systemctl status docker

```

4 .安装Docker 命令补全工具

```
sudo apt-get install bash-completion

sudo curl -L https://raw.githubusercontent.com/docker/docker-ce/master/components/cli/contrib/completion/bash/docker -o /etc/bash_completion.d/docker.sh

source /etc/bash_completion.d/docker.sh

```



##  二、N8N部署： 

1. 创建数据卷

   ```
   docker volume create n8n_data #持久化数据，生命周期独立于容器
   ```

2. 创建容器

   ```
   docker run -it --rm --name n8n -p 5678:5678 -v n8n_data:/home/node/.n8n -e N8N_SECURE_COOKIE=false  docker.1ms.run/n8nio/n8n  #此容器退出会自动销毁，等待后期完善好容器内容，包括域名等之后，在创建持久化容器，同时创建时取消安全验证。
   ```

   如果此时远程下载容器失败，则需要更换docker源：

   ```
   cd /etc/docker //没有这个路径则需要手动创建
   vi daemon.json //没有这个文件会自动创建
   
   #输入如下内容：
   {
       "registry-mirrors": [
       	"https://docker.m.daocloud.io",
       	"https://docker.imgdb.de",
       	"https://docker-0.unsee.tech",
       	"https://docker.hlmirror.com",
       	"https://docker.1ms.run",
       	"https://func.ink",
       	"https://lispy.org",
       	"https://docker.xiaogenban1993.com"
       ]
   }
   
   #加载并更新：
   sudo systemctl daemon-reload && sudo systemctl restart docker
   ```

   

## 三、通过域名访问n8n

由于国内需要进行域名备案，为了省去一些步骤(不推荐)，我们使用域名加指定端口的方式访问n8n

具体操作：

以你的域名 `cos.com`为例，你需要在域名服务商（如阿里云、腾讯云等）的管理后台进行如下配置：

1. **添加A记录**
   - **主机记录**：填写 `n8n`。这表示你将使用 `n8n.cos.com`来访问你的服务。如果你希望直接使用 `cos.com`，则此处填 `@`。
   - **记录类型**：选择 `A`。
   - **记录值**：填写你的**云服务器的公网IP地址**。
   - **TTL**：通常保持默认值即可。

配置完成后，效果如下表所示：

| 访问地址      | 主机记录 | 记录类型 | 记录值 (指向)      |
| :------------ | :------- | :------- | :----------------- |
| `n8n.cos.com` | `n8n`    | A        | `你的服务器公网IP` |
| `cos.com`     | `@`      | A        | `你的服务器公网IP` |

**验证方法**：配置完成后，你可以在本地电脑的命令行（Terminal）中执行 `ping n8n.cos.com`，检查返回的IP地址是否是你的服务器IP，以确保解析已生效。

## 四、n8n持久化高阶应用：

### 方案一：适合域名做过备案的：

先创建目录这个方案包含三个核心文件，它们需要放在服务器的同一个目录下（例如 `~/n8n-workspace/`）。

| 文件                 | 作用                                                         |
| :------------------- | :----------------------------------------------------------- |
| `.env`               | **环境变量文件**，集中管理所有配置（域名、密码、密钥等）。   |
| `docker-compose.yml` | **Docker Compose 编排文件**，定义如何启动 n8n 和 Caddy 服务。 |
| `Caddyfile`          | **Caddy 服务器配置文件**，告诉 Caddy 如何代理您的 n8n 服务并启用 HTTPS。 |

#### 1. 环境变量文件 (`.env`)

请将以下内容保存为 `.env`文件，并**务必修改标注处的值**。

```
# 请将 `n8n.yourdomain.com` 替换为您已解析到服务器IP的域名
N8N_HOST=n8n.yourdomain.com

# n8n 基础认证 - 这是登录n8n Web界面的用户名和密码，请设置得复杂一些
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=您的管理员用户名
N8N_BASIC_AUTH_PASSWORD=您的高强度密码

# 加密密钥 - 用于加密n8n中保存的各类凭证（如API密钥），至关重要！
# 请使用命令 `openssl rand -hex 32` 生成一个并填入此处
N8N_ENCRYPTION_KEY=您通过命令生成的64位十六进制字符串

# 时区
GENERIC_TIMEZONE=Asia/Shanghai
```

#### 2. Docker Compose 文件 (`docker-compose.yml`)

这是核心的编排文件，定义了 n8n 和 Caddy 两个服务

```
version: '3.8'

services:
  caddy:
    image: caddy:latest
    container_name: caddy
    restart: unless-stopped
    ports:
      - "80:80"    # HTTP 端口，用于自动重定向到HTTPS
      - "443:443"  # HTTPS 端口
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile  # 挂载Caddy配置文件
      - caddy_data:/data                  # 持久化Caddy数据（包括SSL证书）
      - caddy_config:/config
    environment:
      - N8N_HOST=${N8N_HOST}  # 传递域名环境变量
    networks:
      - n8n-network

  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    environment:
      - N8N_HOST=${N8N_HOST}
      - N8N_PROTOCOL=https
      - WEBHOOK_URL=https://${N8N_HOST}/
      - GENERIC_TIMEZONE=${GENERIC_TIMEZONE}
      - N8N_BASIC_AUTH_ACTIVE=${N8N_BASIC_AUTH_ACTIVE}
      - N8N_BASIC_AUTH_USER=${N8N_BASIC_AUTH_USER}
      - N8N_BASIC_AUTH_PASSWORD=${N8N_BASIC_AUTH_PASSWORD}
      - N8N_ENCRYPTION_KEY=${N8N_ENCRYPTION_KEY}
    volumes:
      - n8n_data:/home/node/.n8n  # 持久化n8n的工作流和配置数据
    networks:
      - n8n-network
    # 注意：n8n本身不暴露端口到宿主机，外部访问完全通过Caddy代理

volumes:
  n8n_data:
    external: true  # 使用您之前创建的名为 'n8n_data' 的卷
  caddy_data:
  caddy_config:

networks:
  n8n-network:
```

#### 3. Caddy 配置文件 (`Caddyfile`)

这个文件告诉 Caddy 如何处理到达的请求

复制

```
{$N8N_HOST} {
    reverse_proxy n8n:5678
}
```

### 方案二、未做过备案的域名：

当前作者采用的就是这种方案。

对于未备案的域名，我们使用http协议，以及使用域名+端口号的方式实现访问。。

#### 1. 预准备

为了更方便后期使用，我们需要下载一下适配n8n版本的汉化包。

官网地址：**[other-blowsnow/n8n-i18n-chinese: n8n 配置多语言](https://github.com/other-blowsnow/n8n-i18n-chinese)**

如果碰到云服务器访问github速度慢，有两种方式实现下载：

1. 访问[521xueweihan/GitHub520: :kissing_heart: 让你“爱”上 GitHub，解决访问时图裂、加载慢的问题。（无需安装）](https://github.com/521xueweihan/GitHub520)，添加加速服务器。我这边实测不太行，速度太慢，不过之前有成功过，可能和配置有关系。

2. 本地拉取github代码，完成后，通过scp方式推送到云服务器。实测成功。

   ```
   scp 本地文件 name@ip:路径/文件名 
   ```

#### 2. Docker Compose 文件 (`docker-compose.yml`)

使用docker compose方式管理，外加使用持久化数据卷方式存储数据，可以方便我们平滑更新n8n版本而不必担心数据丢失问题。

```
version: '3.8'
services:
  n8n:
    image: n8nio/n8n:latest
    container_name: n8n
    restart: unless-stopped
    ports:
      - "5678:5678"  # 直接暴露端口
    environment:
      # 域名访问需设置 HOST 和 PROTOCOL
      - N8N_DEFAULT_LOCALE=zh-CN
      - N8N_HOST=n8n.cos-star.site
      - N8N_SECURE_COOKIE=false # 允许通过HTTP安全使用Cookie[4](@ref) 
      - N8N_PROTOCOL=http    # 若用 HTTP 则改为 http
      - WEBHOOK_URL=http://n8n.cos-star.site:5678/  # 带端口！
      - TZ=Asia/Shanghai
      # 安全配置（必选！）
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=yufan
      - N8N_BASIC_AUTH_PASSWORD=19773054801zyfZYF
      - N8N_ENCRYPTION_KEY=767a595937a44e2181ad6b6ec4b9708dee8698e94723fe27b912295c98bbff5a
    volumes:
      - n8n_data:/home/node/.n8n
      - /root/n8n-workspace/n8n-for_NoBeiAn_com/root/n8n-workspace/n8n-for_NoBeiAn_com/dist:/usr/local/lib/node_modules/n8n/node_modules/n8n-editor-ui/dd
ist

volumes:
  n8n_data:
    external: true
```

上文中的64未hex密钥可以通过以下指令生成：

```
openssl rand -hex 32
```

配置完成后，在 `docker-compose.yml`文件所在目录执行以下命令：

```
docker compose up -d
```

如果需要停止容器，同样是在`docker-compose.yml`文件所在目录执行以下命令：

```
docker compose down
```

## 恭喜你，到这里已经完成了在云服务器上安装n8n的全套流程，开启新征程吧，Bro。

备注：当前的docker-compose.yaml存储在：~/n8n-workspace/n8n-for_NoBeiAn_com路径下。