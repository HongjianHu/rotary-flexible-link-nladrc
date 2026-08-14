# NLADRC算法说明

本文档说明仓库中Simulink模型采用的二阶非线性自抗扰控制结构。符号以项目代码中的变量名为准；完整推导见文末列出的论文。

## 1. 控制对象的简化形式

将伺服角记为 $x_1=\theta$，伺服角速度记为 $x_2=\dot{\theta}$。未建模动态、柔性杆耦合振动、参数误差和外部扰动统一写成总扰动 $f$：

$$
\dot{x}_1=x_2,\qquad
\dot{x}_2=f+b_0u.
$$

控制器只使用可测伺服角 $\theta$ 形成闭环；柔性杆偏离角 $\alpha$ 用于实验评价，而不是控制器所必需的反馈量。

## 2. NLTD：非线性跟踪微分器

NLTD将参考信号 $v(k)$ 转换为平滑参考 $v_1(k)$ 及其微分估计 $v_2(k)$：

$$
\begin{aligned}
v_1(k+1)&=v_1(k)+h v_2(k),\\
v_2(k+1)&=v_2(k)+h\,\mathrm{fhan}(v_1(k)-v(k),v_2(k),r_0,h_0).
\end{aligned}
$$

模型内部采用韩京清最速控制综合函数 `fhan`。其中 $r_0$ 控制跟踪速度，$h_0$ 控制离散过渡过程的平滑程度。本项目取 $r_0=9$、$h_0=5\times10^{-4}$。

## 3. NLESO：非线性扩展状态观测器

令观测误差 $e=z_1-y$，三阶扩展状态观测器写为：

$$
\begin{aligned}
\dot z_1 &= z_2-\beta_{01}e,\\
\dot z_2 &= z_3-\beta_{02}\,\mathrm{fal}(e,0.5,\delta_0)+b_0u,\\
\dot z_3 &=-\beta_{03}\,\mathrm{fal}(e,0.25,\delta_0).
\end{aligned}
$$

其中 $z_1,z_2$ 分别估计伺服角和角速度，$z_3$ 估计总扰动。非线性函数为：

$$
\mathrm{fal}(e,a,\delta)=
\begin{cases}
|e|^a\operatorname{sign}(e), & |e|>\delta,\\
e/\delta^{1-a}, & |e|\le\delta.
\end{cases}
$$

观测器带宽取 $\omega_o=12$，代码中的带宽参数化关系为：

$$
\beta_{01}=3\omega_o,\qquad
\beta_{02}=3\omega_o^2,\qquad
\beta_{03}=\omega_o^3.
$$

## 4. NLSEF与扰动补偿

定义跟踪误差：

$$
e_1=v_1-z_1,\qquad e_2=v_2-z_2.
$$

非线性状态误差反馈产生虚拟控制量：

$$
u_0=\beta_1\mathrm{fal}(e_1,a_1,\delta)
    +\beta_2\mathrm{fal}(e_2,a_2,\delta).
$$

利用ESO输出的总扰动估计 $z_3$ 进行主动补偿：

$$
u=\frac{u_0-z_3}{b_0}.
$$

控制带宽取 $\omega_c=8$，对应：

$$
\beta_1=2\omega_c,\qquad \beta_2=\omega_c^2.
$$

非线性反馈参数为 $a_1=1.40$、$a_2=1.75$、$\delta=10^{-4}$；输入端在模型中设置了电压饱和环节。

## 5. 信号流

```mermaid
flowchart LR
    R[参考角度] --> TD[NLTD]
    TD --> E[状态误差]
    Y[伺服角测量] --> ESO[NLESO]
    U[控制输入] --> ESO
    ESO --> E
    E --> SEF[NLSEF]
    ESO --> COMP[总扰动补偿]
    SEF --> COMP
    COMP --> U
    U --> PLANT[旋转柔性杆系统]
    PLANT --> Y
```

## 6. 参数来源

控制器参数、物理参数和实验工况来自已网络首发论文《应用NLADRC的旋转柔性杆系统跟踪与抗扰控制设计》以及本仓库保留的最终实验模型。模型内部子系统是算法实现的权威版本；本文档用于解释其结构，不替代Simulink模型。

