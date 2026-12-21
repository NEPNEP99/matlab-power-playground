# matlab-power-playground

[简体中文](#简体中文) | [English](#english)

## 简体中文

一些用 MATLAB / Simulink 折腾电力系统、电机和信号的小实验。

**作者：NEPNEP99**

> 这些文件还没在 MATLAB / Simulink 里重新跑过验证；使用前先按下面的说明，在相应版本中检查依赖并运行。

| 项目 | 方向 | 内容 |
| --- | --- | --- |
| [直流电机机械特性与起动](#直流电机机械特性与起动) | 电机 | 计算他励直流电动机的机械特性，并仿真分段电阻起动过程 |
| [直流电机双闭环调速](#直流电机双闭环调速) | 电机控制 | 电流环与转速环双闭环调速系统的 Simulink 模型和参数脚本 |
| [MOA 雷电冲击仿真](#moa-雷电冲击仿真) | 高电压技术 | 金属氧化物避雷器在理想电路与实际配电网络中的冲击响应 |
| [汽轮发电机并网仿真](#汽轮发电机并网仿真) | 电力系统 | 同步发电机稳态运行、调速励磁与准同期并网过程 |
| [MATLAB 信号发生器](#matlab-信号发生器) | MATLAB 应用 | App Designer 波形生成、显示与数据导出 |
| [IEEE 潮流计算](#ieee-潮流计算) | 电力系统分析 | IEEE 9、14、39 节点系统的牛顿-拉夫逊潮流计算 |

### 目录结构

```text
.
├── README.md                       # 说明都集中在这里
├── LICENSE
├── dc-motor-characteristics/       # 直流电机机械特性与起动
├── dc-motor-cascade-control/       # 直流电机双闭环调速
├── moa-surge-simulation/           # MOA 雷电冲击仿真
├── generator-grid-synchronization/ # 汽轮发电机并网仿真
├── matlab-signal-generator/        # MATLAB 信号发生器
└── ieee-power-flow/                # IEEE 9/14/39 节点潮流计算
```

### 直流电机机械特性与起动

`dc-motor-characteristics/` 中是他励直流电动机的仿真代码，覆盖固有机械特性、改变电枢电阻/电压/磁通的人为机械特性，以及分段起动电阻的电流和转速仿真。

#### 文件

- `dc-motor-characteristics/dc_motor_characteristics.m`：计算电机常数和额定转矩，绘制固有特性及不同参数下的机械特性。
- `dc-motor-characteristics/dc_motor_starter_resistor.m`：采用欧拉法模拟分段切除起动电阻时的电枢电流和转速变化，并打印切除时刻。

#### 运行

```matlab
cd('dc-motor-characteristics')
run('dc_motor_characteristics.m')
run('dc_motor_starter_resistor.m')
```

脚本会新建图窗。参数集中在各脚本开头，改完即可重算。`dc_motor_starter_resistor.m` 中的机械参数含经验设定，解读起动曲线时应以脚本中的参数为准。只依赖 MATLAB 的基础绘图和数值运算功能。

### 直流电机双闭环调速

`dc-motor-cascade-control/` 中是他励直流电动机双闭环直流调速模型。包含 Simulink 动态模型和模型初始化/调节器参数脚本。

#### 文件

- `dc-motor-cascade-control/dc_motor_cascade_control.mdl`：双闭环调速系统模型。该文件使用 MATLAB 新式 OPC 模型容器，但原始扩展名为 `.mdl`，因此保留此扩展名。
- `dc-motor-cascade-control/dc_motor_cascade_parameters.m`：电机、PWM 装置、电流环和转速环等参数及计算值。

#### 运行

```matlab
cd('dc-motor-cascade-control')
run('dc_motor_cascade_parameters.m')
open_system('dc_motor_cascade_control.mdl')
```

确认工作区参数已加载后，在 Simulink 中运行模型。模型保存于 R2024a，包含 Simscape Electrical（Specialized Power Systems）的 DC Machine、Universal Bridge 等模块；工具箱依赖尚未实际运行验证。若当前版本无法识别该 `.mdl` 容器，可以先用对应版本的 Simulink 打开并另存为兼容格式。

### MOA 雷电冲击仿真

金属氧化物避雷器（MOA）的仿真小实验，用于比较避雷器在理想电路和接入配电网络时面对雷电冲击电流的响应。相关的仿真里试过 2.6/50 μs、8/20 μs 双指数波及双斜线波形。

#### 文件

- `moa-surge-simulation/moa_ideal_network.slx`：理想条件下的避雷器冲击仿真模型。
- `moa-surge-simulation/moa_real_network_case1.slx`、`moa-surge-simulation/moa_real_network_case2.slx`：实际网络条件下的两种模型配置。
- `moa-surge-simulation/appendix/images/`：两张代表性的仿真波形图。

![理想网络 50 kA 冲击响应](moa-surge-simulation/appendix/images/ideal_50kA.png)

![实际网络 50 kA 冲击响应](moa-surge-simulation/appendix/images/network_50kA.png)

#### 运行

使用 MATLAB / Simulink 打开所需模型，在模型中选择雷电流波形和对应参数后运行仿真。不同模型的内部电路和波形参数请以模型设置为准。

模型保存于 R2016a，使用 Simscape Electrical（Specialized Power Systems）的 Surge Arrester、RLC Branch、Controlled Current Source 等模块。需要安装与模型兼容的 Simulink 和 Simscape Electrical；本次整理未在 MATLAB 中运行验证。

### 汽轮发电机并网仿真

`generator-grid-synchronization/` 中是基于 Simulink 的汽轮发电机组稳态运行和并网小实验。模型包含发电机、调速与励磁环节、PSS、升压变压器、线路及无穷大系统，用于观察运行参数变化和准同期并网过程。

#### 文件

- `generator-grid-synchronization/generator_grid_synchronization.slx`：汽轮发电机组及并网系统模型。

#### 研究内容

- 比较调速器死区、机械功率、励磁参数、初始转速和电角度对稳态响应的影响。
- 观察电压幅值差、频率差及合闸相角差对并网冲击电流和振荡的影响。
- 这里采用的准同期参考条件为电压差小于 10%、频差小于 0.5%、合闸相角差小于 5°；这只是这套模型里的分析条件，不应替代工程并网规范。

#### 运行

使用包含 Simulink 电力系统模块的 MATLAB 环境打开 `generator-grid-synchronization/generator_grid_synchronization.slx`，检查模型参数后运行。模型保存于 R2024a，使用 Simscape Electrical（Specialized Power Systems）的同步电机、励磁系统、调速器、PSS 和三相线路等模块，并使用 DSP System Toolbox 的 RMS 模块。本次整理未在 MATLAB 中仿真验证。

### MATLAB 信号发生器

MATLAB App Designer 信号发生器，可设置波形参数并在界面中查看生成结果。应用支持正弦波、方波、三角波和锯齿波，并提供幅值、频率、周期数、采样频率、相位、占空比、信噪比、偏移量、颜色和线型等设置。

#### 文件

- `matlab-signal-generator/matlab_signal_generator.mlapp`：App Designer 应用。
- `matlab-signal-generator/signal_generator_importfile.m`：MATLAB 自动生成的数据导入辅助函数；当前应用代码未调用它，可作为读取 MAT 文件的示例。
- `matlab-signal-generator/appendix/images/`：两张界面效果图。

![正弦波界面](matlab-signal-generator/appendix/images/sine_wave_demo.png)

![锯齿波界面](matlab-signal-generator/appendix/images/sawtooth_wave_demo.png)

#### 运行

使用 MATLAB App Designer 打开 `matlab-signal-generator/matlab_signal_generator.mlapp`，点击运行按钮启动界面。可在界面中生成波形，并通过保存功能导出数据文件。

应用包记录的最低支持版本为 R2018a，应用保存于 R2024a。`awgn`、`square` 和 `sawtooth` 需要 Signal Processing Toolbox。

### IEEE 潮流计算

`ieee-power-flow/` 中使用 MATLAB 对 IEEE 9、14 和 39 节点测试系统进行牛顿-拉夫逊潮流计算。每个算例单独放在一个子目录中，包含节点/支路输入表、计算脚本和结果表。

#### 目录

- `ieee-power-flow/IEEE9/`：9 节点系统。
- `ieee-power-flow/IEEE14/`：14 节点系统。
- `ieee-power-flow/IEEE39/`：39 节点系统。

各目录均包含对应节点数命名的潮流脚本、`IEEE*data1.xlsx`、`IEEE*data2.xlsx` 和 `IEEE*result.xlsx`。

#### 运行

在 MATLAB 中切换到所选算例的目录并运行对应脚本，例如：

```matlab
cd('ieee-power-flow/IEEE9')
run('ieee9_power_flow.m')
```

脚本从当前目录读取两份 Excel 输入表，并将结果写入 `IEEE*result.xlsx`，请确保输入工作簿与脚本位于同一目录。脚本使用 `xlsread` / `xlswrite`，不同 MATLAB 版本和操作系统对 Excel 接口的支持可能不同。脚本已转为 UTF-8 编码。

IEEE 9、14、39 节点数据是常用的标准测试系统，不是这里生成的；来源和引用见[数据来源与第三方内容](#数据来源与第三方内容)。

### 运行环境

下面是根据源码和模型中的模块看出来的依赖，具体版本兼容性还得在 MATLAB 里试一下。

| 项目 | 需要或可能需要的环境 |
| --- | --- |
| 直流电机机械特性与起动 | MATLAB 基础功能 |
| 直流电机双闭环调速 | MATLAB、Simulink、Simscape Electrical（Specialized Power Systems）；模型保存于 R2024a |
| MOA 雷电冲击仿真 | MATLAB、Simulink、Simscape Electrical（Specialized Power Systems）；模型保存于 R2016a |
| 汽轮发电机并网仿真 | MATLAB、Simulink、Simscape Electrical、DSP System Toolbox（RMS 模块）；模型保存于 R2024a |
| MATLAB 信号发生器 | MATLAB App Designer（R2018a 及以上）、Signal Processing Toolbox（`awgn`、`square`、`sawtooth`） |
| IEEE 潮流计算 | MATLAB；脚本用 `xlsread` / `xlswrite` 读写 `.xlsx`，通常需要在 Windows 上安装 Excel |

### 目前状态

- 完成了文件清理、README 链接检查、文本编码检查和敏感信息静态扫描。
- 还没在 MATLAB / Simulink 里实际跑过，不能保证所有模型在当前版本下都能直接运行。
- 运行时先检查各模型需要的工具箱和 MATLAB 版本；部分模型是较早版本保存的，打开时可能需要转换格式。

### 数据来源与第三方内容

`ieee-power-flow` 中的输入表来自常用的 IEEE / WSCC 标准测试系统，仅作为潮流计算练习数据：

- **IEEE 9 节点（WSCC 9-bus）**：常见于电力系统教材和标准算例集，例如 J. H. Chow (ed.), *Time-Scale Modeling of Dynamic Networks with Applications to Power Systems*, Springer, 1982。
- **IEEE 14 节点**：American Electric Power System 的 14 节点算例，常用版本由 Rich Christie 录入 Power Systems Test Case Archive（University of Washington），见 <https://labs.ece.uw.edu/pstca/pf14/pg_tca14bus.htm>。
- **IEEE 39 节点（New England 39-bus）**：常见来源包括 M. A. Pai, *Energy Function Analysis for Power System Stability*, Kluwer, 1989，以及 T. Athay, R. Podmore, S. Virmani, “A Practical Method for the Direct Analysis of Transient Stability,” *IEEE Transactions on Power Apparatus and Systems*, Vol. PAS-98, No. 2, 1979。

这些测试系统数据的权利归原出处所有，根目录的 MIT 许可证不替代其原始条款。若需再分发或用于商业用途，请先核对来源说明。

### 许可证

除上述第三方测试系统数据外，本仓库的代码与文档采用 MIT 许可证。详见 [LICENSE](LICENSE)。

### 免责声明

这里只是一些个人学习和实验记录，不构成工程设计依据，也不保证适用于实际电力系统、电机控制或并网场景。按 MIT 许可证，作者不对使用本仓库内容造成的后果承担责任。

---

## English

Some small MATLAB / Simulink experiments on power systems, electric machines, and signal generation.

**Author: NEPNEP99**

> These files have not yet been re-run or verified in MATLAB / Simulink. Before use, check the dependencies and run them in the appropriate versions as described below.

| Project | Area | Contents |
| --- | --- | --- |
| [DC Motor Characteristics and Starting](#dc-motor-characteristics-and-starting) | Electric machines | Computes the mechanical characteristics of a separately excited DC motor and simulates resistor-step starting |
| [DC Motor Cascade Control](#dc-motor-cascade-control) | Motor control | Simulink model and parameter script for a current-loop / speed-loop cascade control system |
| [MOA Lightning Surge Simulation](#moa-lightning-surge-simulation) | High-voltage engineering | Surge response of metal-oxide arresters in an ideal circuit and in an actual distribution network |
| [Generator Grid Synchronization](#generator-grid-synchronization) | Power systems | Steady-state operation, governor and excitation, and quasi-synchronous grid connection of a synchronous generator |
| [MATLAB Signal Generator](#matlab-signal-generator) | MATLAB app | App Designer waveform generation, display, and data export |
| [IEEE Power Flow](#ieee-power-flow) | Power system analysis | Newton-Raphson power flow for IEEE 9-, 14-, and 39-bus systems |

### Repository layout

```text
.
├── README.md                       # documentation lives here
├── LICENSE
├── dc-motor-characteristics/       # DC motor characteristics and starting
├── dc-motor-cascade-control/       # DC motor cascade control
├── moa-surge-simulation/           # MOA lightning surge simulation
├── generator-grid-synchronization/ # generator grid synchronization
├── matlab-signal-generator/        # MATLAB signal generator
└── ieee-power-flow/                # IEEE 9/14/39-bus power flow
```

### DC Motor Characteristics and Starting

The code in `dc-motor-characteristics/` simulates a separately excited DC motor. It covers the natural mechanical characteristic, artificial characteristics obtained by changing the armature resistance, voltage, or flux, and current and speed transients during resistor-step starting.

#### Files

- `dc-motor-characteristics/dc_motor_characteristics.m`: computes the motor constants and rated torque, and plots the natural characteristic and the characteristics for different parameter values.
- `dc-motor-characteristics/dc_motor_starter_resistor.m`: uses Euler's method to simulate the armature current and speed as starting resistor sections are cut out, and prints the switching times.

#### Run

```matlab
cd('dc-motor-characteristics')
run('dc_motor_characteristics.m')
run('dc_motor_starter_resistor.m')
```

The scripts open new figures. Parameters are set at the top of each script, so they can be changed and the calculation rerun. The mechanical parameters in `dc_motor_starter_resistor.m` include empirical values; interpret the starting curves according to the parameters in the script. Only MATLAB's base plotting and numerical operations are required.

### DC Motor Cascade Control

The `dc-motor-cascade-control/` folder contains a cascade-control model for a separately excited DC motor, including a Simulink dynamic model and a script for initializing the model and controller parameters.

#### Files

- `dc-motor-cascade-control/dc_motor_cascade_control.mdl`: cascade-control system model. The file uses MATLAB's newer OPC model container but keeps the original `.mdl` extension.
- `dc-motor-cascade-control/dc_motor_cascade_parameters.m`: motor, PWM device, current-loop, and speed-loop parameters and calculated values.

#### Run

```matlab
cd('dc-motor-cascade-control')
run('dc_motor_cascade_parameters.m')
open_system('dc_motor_cascade_control.mdl')
```

After confirming that the workspace parameters are loaded, run the model in Simulink. The model was saved in R2024a and uses blocks such as DC Machine and Universal Bridge from Simscape Electrical (Specialized Power Systems); the toolbox dependency has not been verified by running it. If your current version cannot recognize the `.mdl` container, open it in the corresponding Simulink version and save it in a compatible format.

### MOA Lightning Surge Simulation

A small metal-oxide arrester (MOA) simulation comparing the arrester's response to lightning surge current in an ideal circuit and when connected to a distribution network. Related simulations explored double-exponential and double-ramp waveforms with 2.6/50 μs and 8/20 μs shapes.

#### Files

- `moa-surge-simulation/moa_ideal_network.slx`: arrester surge simulation model under ideal conditions.
- `moa-surge-simulation/moa_real_network_case1.slx` and `moa-surge-simulation/moa_real_network_case2.slx`: two model configurations for the actual network.
- `moa-surge-simulation/appendix/images/`: two representative simulation waveforms.

![Ideal network, 50 kA surge response](moa-surge-simulation/appendix/images/ideal_50kA.png)

![Actual network, 50 kA surge response](moa-surge-simulation/appendix/images/network_50kA.png)

#### Run

Open the required model in MATLAB / Simulink, select the surge current waveform and corresponding parameters, and run the simulation. Refer to the model settings for the internal circuit and waveform parameters of each model.

The model was saved in R2016a and uses Surge Arrester, RLC Branch, Controlled Current Source, and other blocks from Simscape Electrical (Specialized Power Systems). A compatible Simulink and Simscape Electrical installation is required; these files were not run in MATLAB during this cleanup.

### Generator Grid Synchronization

The `generator-grid-synchronization/` folder contains a small Simulink experiment on the steady-state operation and grid connection of a steam turbine generator set. The model includes the generator, governor and excitation, PSS, step-up transformer, line, and infinite bus, and is used to observe parameter changes and the quasi-synchronous grid-connection process.

#### Files

- `generator-grid-synchronization/generator_grid_synchronization.slx`: steam turbine generator set and grid-connection system model.

#### Study topics

- Compare the effects of governor deadband, mechanical power, excitation parameters, initial speed, and electrical angle on the steady-state response.
- Observe the effects of voltage magnitude difference, frequency difference, and closing phase-angle difference on the inrush current and oscillations during grid connection.
- The quasi-synchronous reference conditions used here are voltage difference below 10%, frequency difference below 0.5%, and closing phase-angle difference below 5°. These are analysis conditions for this model only and are not a substitute for engineering grid-connection standards.

#### Run

Open `generator-grid-synchronization/generator_grid_synchronization.slx` in a MATLAB environment with Simulink power-system blocks, check the model parameters, and run it. The model was saved in R2024a and uses synchronous machine, excitation system, governor, PSS, and three-phase line blocks from Simscape Electrical (Specialized Power Systems), plus the RMS block from DSP System Toolbox. These files were not simulated in MATLAB during this cleanup.

### MATLAB Signal Generator

A MATLAB App Designer signal generator that lets you set waveform parameters and view the generated result in the UI. The app supports sine, square, triangle, and sawtooth waves, with settings for amplitude, frequency, number of periods, sampling frequency, phase, duty cycle, signal-to-noise ratio, offset, color, and line style.

#### Files

- `matlab-signal-generator/matlab_signal_generator.mlapp`: App Designer application.
- `matlab-signal-generator/signal_generator_importfile.m`: an auto-generated MATLAB helper for importing data; it is not called by the current app code and can serve as an example of reading MAT files.
- `matlab-signal-generator/appendix/images/`: two screenshots of the app.

![Sine-wave interface](matlab-signal-generator/appendix/images/sine_wave_demo.png)

![Sawtooth-wave interface](matlab-signal-generator/appendix/images/sawtooth_wave_demo.png)

#### Run

Open `matlab-signal-generator/matlab_signal_generator.mlapp` in MATLAB App Designer and click the Run button to start the interface. Generate waveforms in the UI and export data files with the save function.

The app package records a minimum supported release of R2018a, and the app was saved in R2024a. `awgn`, `square`, and `sawtooth` require Signal Processing Toolbox.

### IEEE Power Flow

The `ieee-power-flow/` folder uses MATLAB to run Newton-Raphson power-flow calculations on the IEEE 9-, 14-, and 39-bus test systems. Each case is kept in its own subfolder with bus and branch input tables, a calculation script, and a result table.

#### Directories

- `ieee-power-flow/IEEE9/`: 9-bus system.
- `ieee-power-flow/IEEE14/`: 14-bus system.
- `ieee-power-flow/IEEE39/`: 39-bus system.

Each folder contains a power-flow script named after its bus count, plus `IEEE*data1.xlsx`, `IEEE*data2.xlsx`, and `IEEE*result.xlsx`.

#### Run

In MATLAB, change to the folder of the selected case and run the corresponding script, for example:

```matlab
cd('ieee-power-flow/IEEE9')
run('ieee9_power_flow.m')
```

The scripts read two Excel input tables from the current folder and write the results to `IEEE*result.xlsx`; keep the input workbooks in the same folder as the script. The scripts use `xlsread` / `xlswrite`; support for Excel interfaces may vary across MATLAB releases and operating systems. The scripts have been converted to UTF-8.

The IEEE 9-, 14-, and 39-bus data are commonly used standard test systems and were not generated here. See [Data sources and third-party content](#data-sources-and-third-party-content) for sources and references.

### Requirements

The dependencies below are inferred from the source code and the blocks used in the models; version compatibility still needs to be tested in MATLAB.

| Project | Environment needed or likely needed |
| --- | --- |
| DC motor characteristics and starting | MATLAB base functionality |
| DC motor cascade control | MATLAB, Simulink, Simscape Electrical (Specialized Power Systems); model saved in R2024a |
| MOA lightning surge simulation | MATLAB, Simulink, Simscape Electrical (Specialized Power Systems); models saved in R2016a |
| Generator grid synchronization | MATLAB, Simulink, Simscape Electrical, DSP System Toolbox (RMS block); model saved in R2024a |
| MATLAB signal generator | MATLAB App Designer (R2018a or later), Signal Processing Toolbox (`awgn`, `square`, `sawtooth`) |
| IEEE power flow | MATLAB; scripts use `xlsread` / `xlswrite` to read and write `.xlsx`, which usually requires Excel on Windows |

### Current status

- File cleanup, README link checking, text-encoding checks, and a static sensitive-information scan are complete.
- The scripts and models have not yet been run in MATLAB / Simulink, so not every model is guaranteed to run directly in the current release.
- Check the required toolboxes and MATLAB release before running; some models were saved in older releases and may need format conversion when opened.

### Data sources and third-party content

The input tables in `ieee-power-flow` come from commonly used IEEE / WSCC standard test systems and are used only as practice data for power-flow calculations:

- **IEEE 9-bus (WSCC 9-bus)**: commonly found in power-system textbooks and standard test-case collections, for example J. H. Chow (ed.), *Time-Scale Modeling of Dynamic Networks with Applications to Power Systems*, Springer, 1982.
- **IEEE 14-bus**: the 14-bus case of the American Electric Power System; a commonly used version was entered by Rich Christie in the Power Systems Test Case Archive (University of Washington), at <https://labs.ece.uw.edu/pstca/pf14/pg_tca14bus.htm>.
- **IEEE 39-bus (New England 39-bus)**: common sources include M. A. Pai, *Energy Function Analysis for Power System Stability*, Kluwer, 1989, and T. Athay, R. Podmore, and S. Virmani, “A Practical Method for the Direct Analysis of Transient Stability,” *IEEE Transactions on Power Apparatus and Systems*, Vol. PAS-98, No. 2, 1979.

The rights to these test-system data belong to their original sources. The MIT License at the repository root does not replace their original terms. Check the source terms before redistributing or using the data commercially.

### License

Except for the third-party test-system data mentioned above, the code and documentation in this repository are licensed under the MIT License. See [LICENSE](LICENSE) for details.

### Disclaimer

This is a collection of personal learning and experiment notes. It is not intended as a basis for engineering design, and it is not guaranteed to be suitable for real power systems, motor control, or grid-connection applications. Under the MIT License, the author accepts no liability for consequences arising from the use of this repository's contents.
