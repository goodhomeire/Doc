# 05-Linux的设备类型

## 主要设备：

- **字符设备**
  - IO的传输过程时以字节为单位的，没有缓冲。比如I2C,SPI都是字符设备。
- **块设备**
  - IO的传输过程是以块为单位的，。（和存储相关的都属于块设备），比如TF卡
- **网络设备**
  - 与前两者不同，是通过SOCKET套接字进行访问。



## 杂项设备描述

杂项设备是字符设备的一种，可以生成设备节点。

设备中存在很多杂项设备，我们可以输入cat/proc/misc命令来查看



- 杂项设备的主设备号相同，均为10，次设备号不同。主设备号相同可以节省内核资源。
- 设备号包含主设备号和次设备号，主设备号在Linux中唯一，次设备号不一定唯一。

  - 设备号是计算机识别设备的一种方式，主设备号相同的被视为同一类设备。相当于电话中的区号
  - 次设备号可以比作电话号码，指向具体的设备。
  - 使用cat /proc/device查看主设备号。

进入源码的include/linux/miscdevice.h中，查看杂项设备的结构体：

```c
struct miscdevice  {
        int minor;//次设备号
        const char *name;//设备名称，即设设备节点
        const struct file_operations *fops;//文件操作集
        struct list_head list;
        struct device *parent;
        struct device *this_device;
        const struct attribute_group **groups;
        const char *nodename;
        umode_t mode;
};
```

杂项设备的文件操作集相关描述在include/linux/fs.h的file_operations结构体中。

```c
struct file_operations {
        struct module *owner;
        loff_t (*llseek) (struct file *, loff_t, int);
        ssize_t (*read) (struct file *, char __user *, size_t, loff_t *);
        ssize_t (*write) (struct file *, const char __user *, size_t, loff_t *);
        ssize_t (*read_iter) (struct kiocb *, struct iov_iter *);
        ssize_t (*write_iter) (struct kiocb *, struct iov_iter *);
        int (*iopoll)(struct kiocb *kiocb, bool spin);
        int (*iterate) (struct file *, struct dir_context *);
        int (*iterate_shared) (struct file *, struct dir_context *);
        __poll_t (*poll) (struct file *, struct poll_table_struct *);
        long (*unlocked_ioctl) (struct file *, unsigned int, unsigned long);
        long (*compat_ioctl) (struct file *, unsigned int, unsigned long);
        int (*mmap) (struct file *, struct vm_area_struct *);
        unsigned long mmap_supported_flags;
        int (*open) (struct inode *, struct file *);
        int (*flush) (struct file *, fl_owner_t id);
        int (*release) (struct inode *, struct file *);
        int (*fsync) (struct file *, loff_t, loff_t, int datasync);
        int (*fasync) (int, struct file *, int);
        int (*lock) (struct file *, int, struct file_lock *);
        ssize_t (*sendpage) (struct file *, struct page *, int, size_t, loff_t *, int);
        unsigned long (*get_unmapped_area)(struct file *, unsigned long, unsigned long, unsigned long, unsigned long);
        int (*check_flags)(int);
        int (*flock) (struct file *, int, struct file_lock *);
        ssize_t (*splice_write)(struct pipe_inode_info *, struct file *, loff_t *, size_t, unsigned int);
        ssize_t (*splice_read)(struct file *, loff_t *, struct pipe_inode_info *, size_t, unsigned int);
        int (*setlease)(struct file *, long, struct file_lock **, void **);
        long (*fallocate)(struct file *file, int mode, loff_t offset,
                          loff_t len);
        void (*show_fdinfo)(struct seq_file *m, struct file *f);
#ifndef CONFIG_MMU
        unsigned (*mmap_capabilities)(struct file *);
#endif
        ssize_t (*copy_file_range)(struct file *, loff_t, struct file *,
                        loff_t, size_t, unsigned int);
        loff_t (*remap_file_range)(struct file *file_in, loff_t pos_in,
                                   struct file *file_out, loff_t pos_out,
                                   loff_t len, unsigned int remap_flags);
        int (*fadvise)(struct file *, loff_t, loff_t, int);

        ANDROID_KABI_RESERVE(1);
        ANDROID_KABI_RESERVE(2);
        ANDROID_KABI_RESERVE(3);
        ANDROID_KABI_RESERVE(4);
} __randomize_layout;
```

此结构体中的成员都对应着一个调用。后续说明作用。

我们现在回到杂项设备的头文件中，其中有如下内容：

```c
#define MISC_DYNAMIC_MINOR      255
extern int misc_register(struct miscdevice *misc);
extern void misc_deregister(struct miscdevice *misc);
```

其中宏定义的作用是让操作系统自动的分配杂项设备的次设备号，避免个人分配次设备号的麻烦。

另外两个函数分别用于注册和注销杂项设备。



## 注册杂项设备的流程



1. 填充miscdevice结构体（一般确定结构体的前三个参数）
2. 填充file_operations结构体，确定杂项设备的文件操作集
3. 使用杂项设备注册函数注册并生成设备节点



## 示例



我们在之前实现的hello驱动上进行更改：

Makefile:

```makefile
ifneq ($(KERNELRELEASE),)

obj-m := misc.o

else

KDIR := /lib/modules/$(shell uname -r)/build
PWD := $(shell pwd)

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	rm -f *.ko *.o *.mod.o *.mod *.symvers *.cmd *.mod.c *.order

endif
```

misc.c杂项设备测试程序：

```c
#include <linux/init.h>

#include <linux/module.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>

struct file_operations fs_test=
{
    .owner = THIS_MODULE
};

struct miscdevice misc_test_dev ={
    .minor = MISC_DYNAMIC_MINOR,
    .name = "hello_misc",
    .fops = &fs_test
};

static int misc_test_init(void)

{
    int ret;
    ret = misc_register(&misc_test_dev);
    if(ret<0)
    {
        printk("misc init failed\n");
    }

    printk("misc init success\n");
    return 0;

}

static void misc_test_exit(void)

{
    misc_deregister(&misc_test_dev);

    printk("misc_test dev deregister\n");

return;

}



module_init(misc_test_init);

module_exit(misc_test_exit);



MODULE_LICENSE("GPL");
```

- 使用make执行编译，生成.ko驱动模块文件
- 切换用户为root，使用insmod+驱动模块名(带文件后缀.ko) 加载驱动模块
- 使用rmmod + 驱动模块名(没有后缀)卸载驱动模块。

**注意：在上述加载和卸载时，如果未发现终端有对应输出，可能时输出重定向问题，可以通过dmesg | tail 查看内核日志中有没有预期输出，如有，则表示驱动正常**
