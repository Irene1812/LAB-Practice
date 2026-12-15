# FPGA Breathing Light Overview

<img width="1400" height="401" alt="1" src="https://github.com/user-attachments/assets/450b968c-2d6a-4c26-a440-054c68dca71c" /></br>

The design of `breathing_light` is divided into two main modules:

1. Breathing Light（Top Module）:
   - Control the speed, brightness variations, and state transitions of the breathing light.
   - 控制呼吸燈的速度、亮度變化及狀態切換。

2. Dual Counter（PWM Generator）:
   - Use two counters and an FSM to generate a PWM signal to control the brightness of an LED.
   - 利用兩個 Counter 和 FSM 產生 PWM 訊號，控制 LED 亮度。

3. Watch the demo video on YouTube: https://youtu.be/fdh5KdrUSqo <br/>

### Board Operation
- rst (SW7) is an active-low reset: 0 = reset (LED off); 1 = operational.
- mode_sel (SW6): 0 = slow breathing; 1 = fast breathing.

### Top Module - Breathing Light

1. Synchronize Mode Process（模式同步程序）
   - Input: clk, rst, mode_sel
   - Output: mode_ff1, mode_sync
   - Synchronizes the external mode selection signal with the FPGA clock domain using a two-stage flip-flop synchronizer.
   - 透過兩級 Flip-Flop 同步外部模式選擇訊號，使 mode_sel 與 FPGA Clock 同步，降低非同步輸入造成亞穩態的風險。

2. Active Divider（除頻值選擇）
   - Input: mode_sync, STEP_DIVIDER, FAST_FACTOR
   - Output: active_div
   - Selects the clock division value according to the selected breathing mode.
   - 根據目前的呼吸模式，選擇對應的時脈除頻值，以控制呼吸燈的快慢。
     - Slow Mode：STEP_DIVIDER
     - Fast Mode：STEP_DIVIDER / FAST_FACTOR

3. Clock Divider（時脈除頻器）
   - Input: clk, rst, active_div
   - Output: step_tick
   - Generates a periodic enable pulse according to the selected clock division value to control the brightness update rate.
   - 根據選定的除頻值產生週期性致能脈衝，控制 LED 亮度更新的速度。

4. FSM Top Process（頂層有限狀態機程序）
   - Input: clk, rst, UB1
   - Output: state
   - Controls the transitions between DK (Darken) and BR (Brighten) states according to the brightness control value.
   - 根據亮度控制值 UB1，控制 DK（亮度降低）和 BR（亮度增加）兩個狀態之間的切換。

5. Upper_bound1 Process（亮度控制程序）
   - Input: clk, rst, step_tick, state
   - Output: UB1
   - Adjusts the upper brightness boundary by decreasing its value in DK state and increasing its value in BR state.
   - 根據目前的狀態與致能脈衝調整亮度上限值，在 DK 狀態遞減，在 BR 狀態遞增。

6. Upper_bound2 Process（反向亮度控制程序）
   - Input: clk, rst, step_tick, state
   - Output: UB2
   - Adjusts the lower brightness boundary in the opposite direction of UB1 to control the PWM duty cycle.
   - 以與 UB1 相反的方向調整亮度下限值，配合 UB1 控制 PWM 的工作週期（Duty Cycle）。<br/>


### Submodule - Dual Counter

1. FSM Process（有限狀態機程序）
   - Input: clk, rst, up1, up2, count1_t, count2_t
   - Output: state
   - Controls the transitions between LOW and HIGH states according to the counter values and brightness control boundaries.
   - 根據計數器數值及亮度控制上下限，控制 LOW 和 HIGH 兩個狀態之間的切換。

2. Counter1 Process（計數器 1 程序）
   - Input: clk, rst, state, up1, up2
   - Output: count1_t
   - Performs count-up operation in the LOW state until the counter reaches the lower brightness boundary.
   - 當目前狀態為 LOW 時執行遞增計數，直到計數器到達亮度下限值。

3. Counter2 Process（計數器 2 程序）
   - Input: clk, rst, state, up1, up2
   - Output: count2_t
   - Performs count-up operation in the HIGH state until the counter reaches the upper brightness boundary.
   - 當目前狀態為 HIGH 時執行遞增計數，直到計數器到達亮度上限值。

4. PWM Output（PWM 輸出）
   - Input: up1, state
   - Output: pwm_t
   - Generates the PWM output signal according to the brightness control boundary and the current FSM state.
   - 根據亮度控制上限值及目前的 FSM 狀態，產生 PWM 輸出訊號，以控制 LED 的亮暗程度。<br/>

<img width="1400" height="899" alt="2" src="https://github.com/user-attachments/assets/7b930005-deff-407f-98ce-e260896fc0c0" />
<img width="1400" height="599" alt="3" src="https://github.com/user-attachments/assets/1cb2bd72-caf2-41d4-9dd6-89ff7f8f7c46" />
<img width="1401" height="405" alt="4" src="https://github.com/user-attachments/assets/6ae60215-1384-47a0-bba1-f1f537b53aff" />
<img width="1399" height="600" alt="5" src="https://github.com/user-attachments/assets/d0c30d2c-9bd4-401e-9627-5982e38efd7b" />
<img width="1400" height="572" alt="6" src="https://github.com/user-attachments/assets/9e1dcb27-5f6a-4c04-a623-c0beb31bdf71" /></br>
