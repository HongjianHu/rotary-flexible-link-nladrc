# 旋转柔性杆NLADRC跟踪与抗扰控制

本项目面向Quanser SRV02旋转柔性杆系统，设计并验证了一套二阶非线性自抗扰控制器（NLADRC）。控制器仅使用伺服角反馈，将柔性杆耦合振动、模型不确定性和外部扰动统一视为“总扰动”，通过扩展状态观测器在线估计并补偿。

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

### Simulink仿真模型

Simulink模型由NLTD、NLSEF、NLESO、总扰动补偿和旋转柔性杆状态空间模型组成。

<p align="center">
  <img src="assets/diagrams/offline-simulink-model.svg" alt="旋转柔性杆NLADRC离线Simulink模型" width="1000"/>
</p>

从左至右，参考角首先经过NLTD生成平滑状态及其微分；NLSEF根据跟踪误差计算虚拟控制量；NLESO估计伺服状态与总扰动，并通过 $z_3/b_0$ 完成在线补偿；右侧状态空间环节输出伺服角 $\theta$ 与柔性杆偏离角 $\alpha$。

### Quanser HIL模型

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
