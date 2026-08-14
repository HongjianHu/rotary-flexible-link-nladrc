# 数据与文件来源

本仓库是从完整研究归档中提炼出的公开展示版本。整理过程中遵循以下原则：

- 原始实验MAT文件只复制和语义化重命名，不修改数值、不平滑、不重新采样。
- HIL模型仅重命名文件，内容保持不变。
- 离线Simulink模型在副本中改用通用 `grt.tlc` 目标，并另存为独立模型名；算法子系统和模型参数结构未重写。
- 论文PDF、Quanser厂商手册、QUARC生成代码、编译产物和重复副本不进入仓库。
- README结果图由仓库内MAT文件通过 `scripts/reproduce_figures.m` 重新生成。

## 核心模型与素材

“源文件SHA-256”用于证明文件来自研究归档；离线模型因另存和配置清理，仓库文件哈希与源文件不同。

| 仓库文件 | 研究归档中的来源 | 源文件SHA-256 |
|---|---|---|
| `models/simulation/nladrc_flexible_link.slx` | `adrc(main result)/simulinkV2/simulinkmodel.slx` | `3e22f657d8c4e8958085a3fe057bdd7f32d9e2cf1b0c7a3d88b84aa522e0422f` |
| `models/hardware/nladrc_tracking_hil.mdl` | `adrc(main result)/experiment/traceExperiment/trace.mdl` | `bac47790f6b1c695677e32e9f073be5a2993eafb7dca84604d971a2423b76c95` |
| `models/hardware/nladrc_disturbance_hil.mdl` | `adrc(main result)/experiment/disturbanceExperiment/disturbance.mdl` | `ca03ac59db4377a5d8a38beda9d901943a6c53898094bc5730a5567562d21243` |
| `models/hardware/pid_comparison_tracking_hil.mdl` | `adrc(main result)/comparation_experiment/traceExperiment/trace.mdl` | `6c9f07ea100e2ed2223c339d0ca553dfd99f11b5d51bd94ae1aab6f833174cf6` |
| `models/hardware/pid_comparison_disturbance_hil.mdl` | `adrc(main result)/comparation_experiment/disturbanceExperiment/disturbance.mdl` | `216a25d2e93273c26d474069938e77d8640cb2b4b8633fa5221a5b8a88b4c719` |
| `assets/hardware/quanser-flexible-link.jpg` | 实验平台现场照片 | `81029968daa2eb7fdd48d5ae1ce7ffefc52997d55d3dc3a3b655c924d8176d91` |
| `assets/hardware/quanser-platform-overview.jpg` | 实验平台现场照片 | `2aa23e20dcabd3461448fce21410fb607054ea79d2714328a6dbaf8664cfaa73` |
| `assets/diagrams/hil-simulink-model.png` | 实验时保存的HIL模型截图 | `d589fcd1e8df242665afac109860c5d6c426ad7e43f2f38f17450ca2dabaa53d` |

当前仓库中的规范化离线模型SHA-256为 `6fc86eeb7cbafb2b8b903cbe2d233fadd0d369334f90eefc850b8b21d61b0b28`。

`assets/hardware/quanser-platform-overview.jpg` 的源照片带有 `EXIF Orientation=6`，在README中会被浏览器显示为竖图。公开版本仅按JPEG原始像素排列移除该方向标记并另存为横图，没有裁切、重绘或增删实验内容；仓库文件SHA-256为 `3ec49d70d305b82b39b8a1e407f96975c4b659700afe9d3c18956a05b6cef084`。

## 实验数据映射

| 仓库目录 | 原始实验场景 |
|---|---|
| `square_tracking_nladrc` | NLADRC，0.1 Hz、±30°方波跟踪 |
| `sine_tracking_nladrc` | NLADRC，0.1 Hz、30°幅值正弦跟踪 |
| `square_tracking_pid` | PID，0.1 Hz、±30°方波跟踪 |
| `step_disturbance_nladrc` | NLADRC，5 s时+1 V、10 s时-1 V阶跃扰动 |
| `step_disturbance_pid` | PID，阶跃扰动对照实验 |
| `sine_disturbance_nladrc` | NLADRC，5 s起施加2 V、0.5 Hz正弦扰动 |

### 数据文件SHA-256

| 文件 | SHA-256 |
|---|---|
| `data/experimental/sine_disturbance_nladrc/control_voltage.mat` | `1bf99d214c3fa36dc656bd52cb91c9fc2f22421b4d6f18c803bf4881ef7172bb` |
| `data/experimental/sine_disturbance_nladrc/measured_alpha.mat` | `2fd984f34bf889a969ab8cae628975f4b1616f2c434e981e05f9cbd96613276f` |
| `data/experimental/sine_disturbance_nladrc/measured_theta.mat` | `df0ef49993968858f50fcbd3a497ecd8386325de23d36bb56e775d85ca7bfc0e` |
| `data/experimental/sine_disturbance_nladrc/reference.mat` | `74eab121da1dff8e614fc90fffcb3ad455801cc64b48c37cc7323ccbfc0ad066` |
| `data/experimental/sine_tracking_nladrc/control_voltage.mat` | `fae58ba72e32373ea417d50dbf6b4c719a545010e8a745d4845ce68fc8b12926` |
| `data/experimental/sine_tracking_nladrc/measured_alpha.mat` | `19023aba7319438c94c814a80c3baa452eeb145fba733734c215eb891e23917e` |
| `data/experimental/sine_tracking_nladrc/measured_theta.mat` | `2440acd846624f79e8c69f93f819717797cd9cecbad10f9ee8a782b7cacf0362` |
| `data/experimental/sine_tracking_nladrc/reference.mat` | `59c82a99e6d76b87aea1117ec390ba8dd544f967b36a77087b6c8707d2569802` |
| `data/experimental/sine_tracking_nladrc/theory_alpha.mat` | `9e7fbf618481465f50c05c024cb55061320787581c43713512573a5f03407395` |
| `data/experimental/sine_tracking_nladrc/theory_theta.mat` | `d949b2219acb6fb9c5ce3369461e890e8fd43c68c4da14e752090dd80e03f0e6` |
| `data/experimental/square_tracking_nladrc/control_voltage.mat` | `8a2898b9b90db65713616607fcbd75fd31d392afdef9d5fd6a21fc7de75e9632` |
| `data/experimental/square_tracking_nladrc/measured_alpha.mat` | `6df54142e0c3cb6245a057ad0cb1b7ebf6d2132d2f665cd37911d2ee766c4c74` |
| `data/experimental/square_tracking_nladrc/measured_theta.mat` | `921909e61d5df9e7f31ac650e4c003a8e077c4b671099feb1a547fe848410692` |
| `data/experimental/square_tracking_nladrc/reference.mat` | `d9d26f8d3f870b9f94660fd8147dc1d3603f7138cfacaecf43e1a837aea17e0a` |
| `data/experimental/square_tracking_nladrc/theory_alpha.mat` | `816147f8ba6e2fe6d97edf31bdf70c0c0f9988d90e3f3311c511f4d130bd3d0a` |
| `data/experimental/square_tracking_nladrc/theory_theta.mat` | `ff635fe5a9881dd6407541ee1a9acc2f1908c500acea0bc90edd2fead65148b7` |
| `data/experimental/square_tracking_pid/measured_alpha.mat` | `5b3832e9a704880e80d574d30280485259943aa40c569bd25d0c818b6afec54c` |
| `data/experimental/square_tracking_pid/measured_theta.mat` | `b943f9cde8703e05ae11877320b543326a577d4f309a012b59bf92facf9bbc15` |
| `data/experimental/square_tracking_pid/reference.mat` | `d9d26f8d3f870b9f94660fd8147dc1d3603f7138cfacaecf43e1a837aea17e0a` |
| `data/experimental/step_disturbance_nladrc/control_voltage.mat` | `50d8fbcf7858f27a66a02189ed2c84794a5b140bde60b73b596aaa3f1103206a` |
| `data/experimental/step_disturbance_nladrc/measured_alpha.mat` | `73411d703baf91e6d70aff3743d6def4fd3aaa3df67fecd97613063d073533ad` |
| `data/experimental/step_disturbance_nladrc/measured_theta.mat` | `42ca71e83be4c3073123bdeae745c0089a018313c991cf6b2c837f4ec100a2e5` |
| `data/experimental/step_disturbance_nladrc/reference.mat` | `74eab121da1dff8e614fc90fffcb3ad455801cc64b48c37cc7323ccbfc0ad066` |
| `data/experimental/step_disturbance_pid/control_voltage.mat` | `0ae5d8ac424c9cc40a6aa5f8f5cb515a81be4fc70791f2f84628c275743f8f4e` |
| `data/experimental/step_disturbance_pid/measured_alpha.mat` | `b914eefc620b6683d4e355d4f959d2e6f6ae93cb847ac7c65e2dfa1c8f0b0529` |
| `data/experimental/step_disturbance_pid/measured_theta.mat` | `d908b49735020516c100161b99efa4591307ab328efab7255b9b01148bae2803` |
| `data/experimental/step_disturbance_pid/reference.mat` | `74eab121da1dff8e614fc90fffcb3ad455801cc64b48c37cc7323ccbfc0ad066` |

> 说明：`step_disturbance_nladrc/reference.mat` 与其他静止抗扰场景使用同一原始参考信号。上表哈希用于仓库交付后的完整性检查；任何后续数据更新都应同步修改此文档。

## 指标口径

- 调节时间、超调量和最大偏移角可由所保留方波数据复现到论文的舍入精度。
- 偏移角IAE和NLADRC控制能耗同样可直接重算。
- 原比赛脚本对伺服角IAE采用“幅值误差”口径，即比较 $|r|$ 与 $|\theta|$；仓库同时给出通常的带符号轨迹误差IAE，避免定义歧义。
- 最终归档中没有保留PID方波跟踪的控制电压文件，因此PID的 `ISCI=10.95` 只作为论文报告值展示，重算列保持 `NaN`。
