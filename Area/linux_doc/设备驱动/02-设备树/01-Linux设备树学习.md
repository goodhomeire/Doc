# Linux设备树学习

## 一、名词认识：

设备树是一种描述硬件的数据结构,它起源于`OpenFirmware(OF)`。

![image-20250804121659348](./assets/image-20250804121659348.png)

1. DT和FDT都是对设备树的简称，不过FDT全称是扁平设备树。
   - 扁平设备树是设备树的一种二进制表示形式，通过将设备树的层次结构转换为线性的、平坦的二进制数据来实现。FDT更易于在嵌入式系统中传输和解析。
   - DT设备树使用的是一种层次结构的数据表示方式，通过树状结构的节点和子节点描述设备之间的关系。每个节点包含设备的属性、寄存器、中断等信息。设备树作为一种文本格式，相对容易编写和阅读。然而，设备树的传输和解析可能相对较慢，特别是在资源受限的环境中。

2. DTS和DTSI

   - *.dts文件是一种ASCII文本对Device Tree的描述，放置在内核的/arch/arm/boot/dts目录。一般而言，一个*.dts文件对应一个ARM的machine。

   - .dtsi文件作用：由于一个SOC可能有多个不同的电路板（对应不同的外设），而每个电路板拥有一个 .dts。这些dts势必会存在许多共同部分，**为了减少代码的冗余，设备树将这些共同部分提炼保存在.dtsi文件中**，供不同的dts共同使用。*.dtsi的使用方法，类似于C语言的头文件，在dts文件中需要进行include *.dtsi文件。当然，dtsi本身也支持include 另一个dtsi文件。

3. DTC

   - DTC为编译工具，它可以将.dts文件编译成.dtb文件。DTC的源码位于内核的scripts/dtc目录，内核选中CONFIG_OF，CONFIG_DTC，编译内核的时候，主机可执行程序DTC就会被编译出来。操作如下:

     ```shell
     cd /linux
     vim .config
     #在打开的.config文件中配置CONFIG_DTC和CONFIG_OF为y
     
     cd /linux/scrpit/dtc
     #此处存储着dtc源码和编译好的dtc.o文件
     ```

     

4. **DTB**

   DTC编译`*.dts`生成的二进制文件(`*.dtb`)，`bootloader`在引导内核时，会预先读取`*.dtb`到内存，进而由内核解析。



## 二、设备树源码

### 1. 示例流程

 准备工作：

```shell
mkdir && cd  my_workspace
touch my_dev_tree.dts//创建dts设备树
```

dis文件描述：

```dts
/dts-v1/; ##为版本描述，必须
/ {

};##根节点描述
```

执行编译指令：

```shell
方法一：
编译器名称  -I输入 dts表示dts文件格式  -O输出 dtb表示输出格式为dtb格式 -o编译设备树源码生成dtb文件名称 也就是xxx.dtb xxx.dts表示我们要编译的设备树源码。
dtc -I dts -O dtb -o xxx.dtb xxx.dts
方法二：
在内核中使用 make dtbs。会编译内核中所有的dts，dtsi设备树
```

### 2. 设备树语法：

1. 设备树根节点：

   根节点是设备树**必须**包含的节点，根节点的名称是/ 。

   ```
   /dts-v1/; //第一行表述dts文件版本，必须有
   / {  //根节点
   
   };
   ```

2. 设备树子节点：

   节点名称：

   格式：[label:]node-name[@unit-address]{

   ​	[properties definitions]

   ​	[child nodes]

   };

   ![image-20250804153030572](./assets/image-20250804153030572.png)

   示例：![image-20250804155100215](./assets/image-20250804155100215.png)

注意事项：**同级节点下的名称不能相同，不同级别下的节点名称可以相同**

3. 节点属性：

   节点中可以包含各种属性，这些属性用来描述硬件信息。

   - reg属性

     ​	reg = <address1 length1 address2 length2·······>，其中的address1等表示的是其实地址，length1等表示的是这段地址的长度。我们可以描述多段地址。

     ​	

     ![image-20250804155038898](./assets/image-20250804155038898.png)

     

   - #address-cell和#size-cells属性

     reg的属性值为可变参数，其可有几个地址和几个长度由 #address-cell和#size-cells属性决定的。这两个属性用于描述**子节点**中的reg属性的地址和长度信息。

     **注意，这里的两个属性描述的是子节点的reg属性**，而不是自身节点

     ![image-20250804155741252](./assets/image-20250804155741252.png)

     ![image-20250804155958718](./assets/image-20250804155958718.png)

   - model属性：

     用于表述设备信息，为字符串类型。

     ![image-20250804160415324](./assets/image-20250804160415324.png)

   - status属性

     表示设备的状态。同样为字符串类型

     ![image-20250804160602036](./assets/image-20250804160602036.png)

   - compatible属性：

     compatible属性用于设备和驱动之间进行匹配，匹配成功后执行驱动中的probe函数，完成驱动的注册和初始化工作。而compatible就是双方用于匹配的名称。

     此时，probe函数会从设备树描述中拿到设备的reg寄存器地址等，然后就和我们在嵌入式操作中的初始化等套路一致。

     ![image-20250804160659396](./assets/image-20250804160659396.png)

   4. 设备树特殊节点：

      - 特殊节点aliases用于定义别名：

        除了上述我们通过添加label给节点添加别名，还可以使用aliases节点来批量定义别名。方便排序。

        ![image-20250804162628223](./assets/image-20250804162628223.png)

        ![image-20250804162925555](./assets/image-20250804162925555.png)

        ![image-20250804162156109](./assets/image-20250804162156109.png)

      - closen节点；uboot可以给内核传递参数。尤其是参数bootargs。通过closen节点，我们可以设置uboot传递的bootargs参数。

        **注意：**此节点必须是根节点的子节点。

        ![image-20250804163447039](./assets/image-20250804163447039.png)

      - device-type属性

        device-type属性的值是字符串，只能用于cpu或者memory节点进行描述。

        ![image-20250804163832778](./assets/image-20250804163832778.png)

      - 自定义属性：

        

        ![image-20250804163953202](./assets/image-20250804163953202.png)

      - 

   总结：设备树是用来描述硬件设备地址，类型和相关信息和归属的树状结构。

## 3. 设备树实例：



![image-20250804185337692](./assets/image-20250804185337692.png)

![image-20250804185455650](./assets/image-20250804185455650.png)

![image-20250804185501438](./assets/image-20250804185501438.png)

1. 对于拥有中断的设备:
   - 设备树中通过interrupt-controller关键字表示设备包含有中断控制器;
   - 通过#interrupt-cells属性指定其他节点使用当前设备中断时，需要几个cell来表示一个中断信息.

2. 而对于需要在设备树中使用到中断的设备节点，需要使用interrupt-parent=<&xxxx>来表示中断链接的中断控制器节点，接着按照与之对应的中断控制器在#interrupt-cells中要求填充的数据数量，来填充自身节点的interrupt属性。

![image-20250804191257039](./assets/image-20250804191257039.png)

上述写法表示的是gic2中断处理器和gic1中断处理器的级联。



![image-20250804191345862](./assets/image-20250804191345862.png)

上述写法和第三节开头的三星写法一致，用于定义多组中断。

中断扩展 interrupt-extended

属性名称：interrupt-extended

值类型: <phandle>  <prop-encoded-array>

说明:

interrupts-extended属性列出了一个设备产生的中断。当一个设备连接到多个中断控制器时，应使用interrupts-extended而不是interrupts，因为它为每个interrupt specifier编码了一个父级phandle。

示例：

这个例子显示了一个有两个中断输出的设备是如何连接到两个独立的中断控制器的，将使用interrupt-extended属性来描述连接。 pic是一个中断控制器，#interrupt-cells设定为为2，而gic是一个中断控制器，##interrupt-cells设定为1。

interrupts-extended = <&pic 0xA 8>, <&gic 0xda>;

中断和中断-扩展属性是相互排斥的。一个设备节点应该使用一个或另一个，但不能同时使用。只有在需要与不理解interruptsextended的软件兼容时，才允许同时使用。

如果interrupts-extended和interrupts都存在，那么interrupts-extended优先。



### 3.2 设备树实例：描述中断

在设备树中描述设备中断信息之前，先去设备驱动driver中去找到匹配的compatible属性值，这样才能将设备信息和设备驱动正确链接。

 ![image-20250805180413184](./assets/image-20250805180413184.png)

### 3.3 设备树实例：描述时钟或者时钟树

设备中时钟配置一般以时钟树的形式存在。我们描述好的时钟树设备树会由驱动来解析并配置时钟，实现时钟的初始化和注册.

在设备树中，时钟分为**生产者**和**消费者**。

1. 生产者属性：

   - clock-cells属性：表示时钟输出的路数。

     ![image-20250806144942290](./assets/image-20250806144942290.png)

     当clock-cells**>=1时**，代表有多路时钟输出。

   - clock-output-names属性:输出时钟的名字。

     ![image-20250806145231924](./assets/image-20250806145231924.png)

   - clock-frequence时钟频率属性：

     ![image-20250806145456204](./assets/image-20250806145456204.png)

   - assigned-clocks和assigned-clock-rates属性:

     一般成对使用，当输出多路时钟时，为每一路时钟进行编号。

     ![image-20250806145720636](./assets/image-20250806145720636.png)

     

   - clock-indices属性:可以用于指定索引号，不使用这个属性，则默认的clock-output-names和index的对应关系就是0，1，2······如果对应关系不是线性的，我们就可以通过clock-indices属性来定义映射到clock-output-names的index。

     ![image-20250806152707932](./assets/image-20250806152707932.png) 

   - assigned-clock-parents:用来设定时钟的父时钟

     ![image-20250806163516225](./assets/image-20250806163516225.png)

2. 消费者属性:

   - clocks属性和clock-names属性:

     用于指定使用的时钟源和消费者中时钟的名称。

     ![image-20250806163801264](./assets/image-20250806163801264.png)

   ![image-20250806163948275](./assets/image-20250806163948275.png)

   

   

### 3.4 设备树实例：CPU

![image-20250806164352065](./assets/image-20250806164352065.png)

![image-20250806165032900](./assets/image-20250806165032900.png)

![image-20250806165102587](./assets/image-20250806165102587.png)

![image-20250806165153331](./assets/image-20250806165153331.png)

![image-20250806165235288](./assets/image-20250806165235288.png)

### 3.5 设备树实例：GPIO

![image-20250806171143959](./assets/image-20250806171143959.png)

![image-20250807113008324](./assets/image-20250807113008324.png)

关注第三点，使用data-gpios=<%gpio1,12,0>来指定具体的GPIO引脚，其中的data-gpios为自定义属性，用于标记实际用途。例如在屏幕外设设备树钟使用到是spi通信，此时使用mosi-gpio属性来表述一个使用到的引脚，其他类同。

![image-20250807114510341](./assets/image-20250807114510341.png)

这里说明一下gpio-ranges属性：<&foo 0 20 10>;一般用于和pinctrl节点进行io引脚映射。

设备树中用这个属性来创建映射关系，将第20-29的引脚映射到foo节点对应的0-9这10个引脚上。也就是说&后跟的是节点名称，第一个参数表示的是节点的起始映射引脚，第二个参数表示的实际硬件引脚的起始，第三个参数表示的映射的引脚数。



### 3.6 设备树实例：pinctrl

- ​	 pinctrl-names属性：表示设备的状态，可以有多个。每个状态都是字符串，通过逗号隔开。
- 每个pinctrl-names状态都需要对应不同的引脚配置。即pinctrl-index。从0开始递增。pinctrl-0所对应的或者说引用的对象就是节点，节点内容就是对应状态的引脚配置。这个节点是服务端的内容



![image-20250807143758505](./assets/image-20250807143758505.png)

![image-20250807144355336](./assets/image-20250807144355336.png)

下述例子说明，一个pinctrl状态对应的引脚配置不一定在一个节点中，如下图：

![image-20250807144405906](./assets/image-20250807144405906.png)

![image-20250807145702055](./assets/image-20250807145702055.png)

![image-20250807174219680](./assets/image-20250807174219680.png)

rockchip.pins = <0 12 RK_FUNC_GPIO &pefg_pull_up>;参数表达的是，把gpio0的第12引脚作为gpio外设，并设置为上拉。

![image-20250807192356049](./assets/image-20250807192356049.png)

电容两端电压不会/不能突变，用于自举升压电路。另外，复习boot-booster电路
