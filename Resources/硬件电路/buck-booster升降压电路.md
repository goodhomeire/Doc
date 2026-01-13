# buck-booster升降压电路

## 前提知识：

**电容电压不能突变，用于电压滤波**

**电感电流不能突变，用于电流滤波**

电感电容均可以作为储能器。

## 一、buck降压电路

buck电路主要通过pwm波脉宽不同，控制电源供电的占空比，通过电容滤波后，将输出的电源pwm方波变为更为平滑的驱动电压给负载供电。但是只使用电容的话，由于电容在充放电过程中，电压还是会存在变化，进而导致负载的电流发生变化。我们为了避免电流变化，引入电感来降低这种变化，从而提高负载电压电流的稳定性。

原理图如下：

![image-20250811171043440](./assets/image-20250811171043440.png)

其中的二极管作用为续流，当开关管断开时，电感仍可以通过二极管实现电流闭环。

拓扑结构公式推导：[手撕Buck！Buck公式推导过程_buck电路输出电压公式-CSDN博客](https://blog.csdn.net/weixin_42005993/article/details/120144144)

## 二、booster电路：

为了方便理解Boost电路，我们需要直到升压的核心是**电感电流不能突变**。如何理解？当电源给电感充能时，电感中的电流会逐步增大，此时关断开关管，由于电感电流不能突变，此时电感仍需要以较大电流来输出，由于电流较大，进而加大负载两端时，电压就会被直接通过电源供电的电流要大(可以理解为电感近乎短路，电流上限远高于负载)。请查看：[升压电路原理 5V电源如何上升到12V？_哔哩哔哩_bilibili](https://www.bilibili.com/video/BV1G34y1d7m4/?spm_id_from=333.1007.top_right_bar_window_history.content.click&vd_source=0afbfb5a8f539b9503e0d72ce19f6db4)

[手撕Boost！Boost公式推导及实验验证](https://mp.weixin.qq.com/s?__biz=Mzk0NjIxODM3Mg==&mid=2247486612&idx=1&sn=b3d95c6403c31738324e68e71a85268b&chksm=c308387ff47fb169339b09746e293ea8e9ecb8454d6d776e307cb4ebbb2da17f1e32822a3daf&scene=21#wechat_redirect)



## 三、buck-boost电路：

![image-20250811184434283](./assets/image-20250811184434283.png)