# SEGGER_RTT使用指南

## 一、安装

首先安装Jlink，这里不做赘述。

进入C:\Program Files\SEGGER\JLink\Samples\RTT目录下，这里存放着对应Jlink版本的RRT压缩包。解压后，复制其中的RTT等文件(共5个)：

![image-20250819114642848](./assets/image-20250819114642848.png)

![image-20250819114650730](./assets/image-20250819114650730.png)

将上述5个文件添加到工程中并重新编译，完成SEGGRER_RTT引入。

在程序中通过：

```c
#include "SEGGER_RTT.h"

int main(void)
{
    SEGGER_RTT_Init();
  	SEGGER_RTT_printf(0, "Hello world !");  // 原接口
    
}
```

实现基本使用。



## 二、进阶使用

- 

  ```c
  #include <stdio.h>
  #include <stdlib.h>
  #include <string.h>
  
  //Debug mode On/Off switch 
  #define DEBUG                   1 //set=0, disable all LOG lines
  
  //select one of the following "printf" retarget methods
  #define PRINTF_UART             0 //printf using UART port, 1-use this, 0-not
  #define PRINTF_RTT              1 //printf using Segger RTT, 1-use this, 0-not
  #define PRINTF_SWO              0 //printf using SWO port, 1-use this, 0-not
  #define PRINTF_CDC              0 //printf using USBD_CDC, 1-use this, 0-not
  
  #if ((PRINTF_UART + PRINTF_CDC + PRINTF_SWO + PRINTF_RTT) != 1)
  #error "!!!!!! printf retarget function Not define or Multi-defined !!!!!!"
  #endif
  
  #if DEBUG
    #if PRINTF_RTT
      #include "SEGGER_RTT.h"
      #define LOG(format, args...)  SEGGER_RTT_printf(0, "[%s:%d] "format, __FILE__, __LINE__, ##args)
      #define printf(format, args...)  SEGGER_RTT_printf(0, format, ##args)
      
    #else //#if PRINTF_RTT
      #define LOG(format, args...)  printf("[%s:%d] "format, __FILE__, __LINE__, ##args)
      
      #if PRINTF_CDC
      #include "usbd_cdc_if.h"
      #endif
      
      int fputc(int ch, FILE *f)
      {
        #if PRINTF_UART
          HAL_UART_Transmit(&huart3, (uint8_t*)(&ch), 1, 1000); //UART3
          
        #elif PRINTF_SWO
          ITM_SendChar(ch);
          
        #elif PRINTF_CDC
          uint8_t u8Temp = 0;
          while(CDC_Transmit_FS((uint8_t*)(&ch), 1) != USBD_OK)
          {
            HAL_Delay(1);
            if (++u8Temp >= 3) break;
          }
        #endif //#if PRINTF_UART
          
        return(ch);
      }
    #endif //#if PRINTF_RTT
    
  #else //#if DEBUG == 0
    #define LOG(args...) //disable all LOGs when compiling
  #endif //#if DEBUG
  
  ```

  