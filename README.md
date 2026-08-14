# 旋转柔性杆NLADRC跟踪与抗扰控制

本项目面向Quanser SRV02旋转柔性杆系统，设计并验证了一套二阶非线性自抗扰控制器（NLADRC）。控制器仅使用伺服角反馈，将柔性杆耦合振动、模型不确定性和外部扰动统一视为“总扰动”，通过扩展状态观测器在线估计并补偿。

项目来源于第一届自抗扰控制设计大赛，获**一等奖**。相关研究成果已网络首发：胡宏剑、王晴、辛斌、张佳，《应用NLADRC的旋转柔性杆系统跟踪与抗扰控制设计》，《实验室研究与探索》，2026，[CNKI网络首发页面](https://link.cnki.net/urlid/31.1707.T.20260407.1623.066)。

> 本仓库是公开展示与复现版本：保留核心Simulink模型、真实实验数据、硬件照片和指标脚本，不收录论文PDF、厂商手册、QUARC生成代码及重复归档文件。

<table>
  <tr>
    <td align="center"><strong>Quanser柔性杆实验装置</strong></td>
    <td align="center"><strong>伺服单元与功率放大器</strong></td>
  </tr>
  <tr>
    <td><img src="assets/hardware/quanser-flexible-link.jpg" alt="Quanser SRV02柔性杆实验装置" width="430"/></td>
    <td><img src="assets/hardware/quanser-platform-overview.jpg" alt="Quanser平台与功率放大器" width="430"/></td>
  </tr>
</table>

## 项目亮点

- 完成旋转柔性杆动力学分析、NLADRC设计、参数整定、理论仿真和Quanser半实物实验。
- 控制结构由NLTD、NLESO和NLSEF组成，无需将柔性杆偏离角作为控制反馈量。
- 在0.1 Hz、±30°方波和正弦跟踪，以及±1 V阶跃、2 V/0.5 Hz正弦扰动下完成验证。
- 保留PID基线，在相近调节时间下显著降低柔性振动、超调和控制能耗。
- 仓库内MAT文件来自真实实验采集，结果图可以通过MATLAB脚本重新生成。

## 控制架构

```mermaid
flowchart LR
    REF[参考角度] --> NLTD[非线性跟踪微分器]
    NLTD --> ERR[状态误差]
    SENSOR[编码器伺服角] --> NLESO[非线性扩展状态观测器]
    CTRL[控制电压] --> NLESO
    NLESO --> ERR
    ERR --> NLSEF[非线性状态误差反馈]
    NLESO --> COMP[总扰动补偿]
    NLSEF --> COMP
    COMP --> CTRL
    CTRL --> PLANT[SRV02旋转柔性杆]
    PLANT --> SENSOR
```

HIL模型通过QUARC的HIL Read/Write模块读取编码器与应变片信号，并向伺服电机下发控制电压：

![Quanser HIL Simulink模型](assets/diagrams/hil-simulink-model.png)

算法方程、非线性函数和带宽参数化关系见 [docs/algorithm.md](docs/algorithm.md)。

## 核心参数

| 参数 | 数值 | 含义 |
|---|---:|---|
| $r_0$ | 9 | NLTD加速度跟踪因子 |
| $h_0$ | 0.0005 | NLTD滤波/平滑因子 |
| $\omega_c$ | 8 | 控制器设计带宽 |
| $\omega_o$ | 12 | 扩展状态观测器带宽 |
| $a_1$ | 1.40 | 第一非线性反馈幂次 |
| $a_2$ | 1.75 | 第二非线性反馈幂次 |
| $\delta$ | 0.0001 | NLSEF线性区间宽度 |
| $\delta_0$ | 0.0005 | NLESO线性区间宽度 |
| $b_0$ | 72.4605 | 控制增益估计 |

完整物理参数和派生增益位于 `scripts/nladrc_parameters.m`。

## 仓库结构

```text
models/simulation/   可在普通Simulink中运行的理论模型
models/hardware/     Quanser/QUARC跟踪、抗扰及PID对照模型
scripts/             参数、离线仿真、指标重算和绘图入口
data/experimental/   六组筛选后的真实实验MAT数据
assets/              硬件照片、模型截图和可再生结果图
docs/                算法说明及文件来源/哈希记录
```

## 环境要求

### 离线仿真与数据复现

- MATLAB R2024b（已验证）
- Simulink

理论模型不包含HIL硬件模块，可在没有Quanser设备的环境中运行。

### HIL硬件实验

- Quanser SRV02 Rotary Flexible Link
- Quanser功率放大器和数据采集接口
- MATLAB/Simulink与匹配版本的Quanser QUARC

`models/hardware` 中的模型用于保存真实实验配置。没有设备、许可证和正确接线时请勿运行；在普通MATLAB中加载时出现QUARC模块缺失提示属于预期行为。

## 快速开始

在MATLAB中进入仓库根目录后执行：

```matlab
addpath("scripts");

% 运行不依赖硬件的Simulink模型
results = run_offline_simulation();

% 从真实方波实验数据重算指标
metrics = compute_metrics();

% 重新生成README使用的结果图
reproduce_figures();
```

`run_offline_simulation` 返回 `time`、`reference`、`servo_angle`、`deflection_angle` 和 `parameters` 字段；`compute_metrics` 同时列出原始数据重算值与论文报告值。

## 实验结果

### 方波与正弦跟踪

<p align="center">
  <img src="assets/results/square_tracking.png" alt="NLADRC方波跟踪实验" width="820"/>
</p>

<p align="center">
  <img src="assets/results/sine_tracking.png" alt="NLADRC正弦跟踪实验" width="820"/>
</p>

### PID对照

<p align="center">
  <img src="assets/results/pid_comparison.png" alt="NLADRC与PID跟踪和振动对照" width="820"/>
</p>

| 跟踪指标 | NLADRC | PID |
|---|---:|---:|
| 平均调节时间（2%） | 0.579 s | 0.561 s |
| 平均超调量 | 0.68% | 2.83% |
| 柔性杆最大偏移角 | 3.43° | 23.64° |
| 伺服角IAE（论文口径） | 0.404 | 0.246 |
| 偏移角IAE | 0.091 | 0.234 |
| 控制能耗ISCI | 2.72 | 10.95 |

相较PID，NLADRC将柔性杆最大偏移角降低**85.5%**、偏移角IAE降低**60.9%**、控制能耗降低**75.1%**。PID的伺服角IAE略低，因此更准确的结论是：NLADRC在保持相近调节时间的同时，以少量伺服跟踪误差换取了显著更好的抑振、超调和能耗综合表现。

### 抗扰实验

<p align="center">
  <img src="assets/results/disturbance_rejection.png" alt="阶跃和正弦扰动抑制实验" width="820"/>
</p>

- 阶跃扰动：系统静止时在5 s施加+1 V、10 s施加-1 V扰动。
- 周期扰动：系统稳定后从5 s起施加2 V、0.5 Hz正弦扰动。

## 指标复现说明

- 调节时间、超调、最大偏移角、偏移角IAE和NLADRC能耗均可由仓库数据重算。
- 原比赛脚本的伺服角IAE采用幅值误差 $||r|-|\theta||$；脚本同时给出更常见的带符号轨迹误差 $|r-\theta|$。
- 归档中没有PID方波跟踪控制电压，因此PID的 `ISCI=10.95` 标记为论文报告值，重算列为 `NaN`，不使用推测数据补齐。
- 文件来源、重命名关系和SHA-256见 [docs/provenance.md](docs/provenance.md)。

## 当前限制

- 当前公开版本验证了R2024b下的离线模型和数据重绘流程；HIL模型必须在具有QUARC许可证和对应硬件的环境中运行。
- 离线模型用于解释控制算法和理论响应，不等同于完整硬件实时链路。
- 本仓库不包含论文PDF和Quanser厂商文档，请通过正式出版页面与厂商渠道获取。

## 使用说明

本仓库暂不附加开源许可证，仅用于个人项目展示与学术交流。MATLAB、Simulink、QUARC和Quanser为其各自权利人的商标或产品。
