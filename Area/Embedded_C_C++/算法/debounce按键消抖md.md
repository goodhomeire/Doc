# 按键消抖：Debounce算法

debounce采用的思想类似状态机，通过将前值和现值做比较，当两值相同时，表示进入稳态。

在实际应用中，我们需要先规定按键的按键的默认未按下状态的电平。以此确定，debounce函数中的默认未按下状态值。

例子：

输出为1表示按下，输出为0表示未按下。

```c
uint8_t debounce(uint8_t value)
{
    static uint8_t preview =0x00;
    static uint8_t output  = 0x00;//默认为未按下稳态
    
    output |=(preview & value);
    output &=(preview | value);
    
    preview = current;
    
    return output;
}
```

 在上式中，我们的debounce函数可以同时对8个按键进行记录，当我们更改preview，output以及current的类型时，可以支持更多按键的记录。

debounce函数的核心思想就是只输出稳态的数据，我们可以搭配定时器来进行轮询而不是通过死等来进行消抖。

我们在使用debounce函数进行消抖时，需要注意按键电平和debounce函数逻辑电平的匹配。我们默认按键的电平逻辑为按下时高电平，未按下低电平。但其实在电路设计时，我们可能更多的使用高电平作为按键未按下，低电平表示按键按下的逻辑。为了保持程序的可维护性，我们需要确保逻辑和实际电路选项相匹配。**在实际应用中将默认为上拉的按键在preview中仍然中0表示，在传入debounce函数前，对相应的按键位数进行取反，以符合算法逻辑。**