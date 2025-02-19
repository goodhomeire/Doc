## 配置ESP32工程

### 一、创建工程：

1. 复制官方的sample_project工程(我的路径如下：G:\code_tool\Espressif\frameworks\esp-idf-v5.3.1\examples\get-started)到自己的目录下。

2. 使用vscode打开复制好的工程,默认已经在vscode中配置好ESP32的开发环境，点击如下图标，选择自身使用esp32芯片：

   ![image-20241130212537159](./配置esp工程/image-20241130212537159.png)

3. 选择完成后点击如下图标配置当前esp32芯片的内存大小：

   ![image-20241130212903639](./配置esp工程/image-20241130212903639.png)

此时，最基础的esp32工程就配置完成。

如果是在ESP-IDF外部手动创建的工程，可能会报错一大顿头文件和宏定义找不到，此时是vscode无法索引到本地ESP-IDF位置，使用shift+ctrl +p，调出辅助命令行后，搜索添加vscode配置文件夹，此时，会自动帮我们添加ESP-IDF位置，解决上述报错。



### 二、添加组件：

 [ESP-IDF组件管理工具](..\..\..\ESP32\ESP32-S3\sample_project) 此链接可下载官方提供的第三方组件

#### 1、如何添加第三方库到自身工程：

​	方式一：

​	手动在工程中创建idf_component.yml文件，并复制我们在链接中找到的第三方库名称。如下：

![image-20241201000145574](./配置esp工程/image-20241201000145574.png)

![image-20241201000223557](./配置esp工程/image-20241201000223557.png)

根据上述模板添加自身需要的第三方库和对应的版本。

在上述过程中，添加模板的操作可能需要重新选择一下芯片或者更新一下工程：

![image-20241201164210936](./配置esp工程/image-20241201164210936.png)



方式二、

在VSCode中打开ESP-IDF终端：

![image-20241201000355423](./配置esp工程/image-20241201000355423.png)

复制粘贴对应三方库的如下指令到终端中执行：

![image-20241201000650552](./配置esp工程/image-20241201000650552.png)





### 三、ESP-BSP项目：

其中有包含关于显示的的示例工程，在esp_s3_eye工程中，用户可以根据内容进行学习。

### 四、ESP-WHO项目：

其中包含照片显示和颜色设置业务。

### 五、创建自己的图像：

通过对象软件可以生成自己的logo.h文件。

另外关于工程的int类型16位真彩色颜色的设置是采用rgb565格式的，用户可以通过snipaste来截取颜色并使用shift键转换为整体，再通过按键C复制。此时得到RGB为RGB888格式，需要转换为RGB565格式，其实就是将R,G,B三个通道值的最低三位分别去除即可，再整合计算对应的16进制类型。

举例如下：

​	有截取到的图像信息为：

​	#4966ab

​	分开为R,G,B三个通道分别为：

​	**49，66，ab**

​	将上述转换为二进制：

​	**01001001，01100110，10101011**

​	分别取出最低三位后：

​	**01001，01100，10101**

​	拼接并转换为16进制：

​	**010010110010101 -> 2595**

​	另外，由于LCD采用MSB格式，所以需要高位和低位byte位置调换：

​	**2595 -> 9525**

至此转换完成。

### 六、ESP-ADF语音框架：

通过gitee克隆adf仓库：git clone --recursive https://gitee.com/EspressifSystems/esp-adf.git

将ADF根目录添加到环境变量中：名称为ADF_PATH

由于我们使用ESP-IDF的vscode插件进行开发，我们需要在插件中设置ADF的位置：

![image-20250122172754762](./assets/image-20250122172754762.png)

上面我们是从gitee拉取的仓库，这里就选择对应的gitee仓库即可

## 七、ESP UAC设备

当我们在程序中修改对应的UAC设备采样率时，需要在设备管理器中卸载设备驱动，重新上电设备。这是因为windows有记忆存储功能，需要我们手动更新一下。

## 八、内联函数说明

使用关键字**`inline`**并不是那么可靠的，在函数声明后缀添加 __attribute((always_inline))，让编译器实现内联。

另外补充一下：对于gcc编译器，我们也可以通过关键字__attribute __（（always_inline））强制内联。vs采用关键字 __forceinline

```c++
static inline bool uart_ll_is_tx_idle(uart_dev_t *hw)
static inline bool uart_ll_is_tx_idle(uart_dev_t *hw) __attribute((always_inline));
```

