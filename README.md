# Nexys 4 DDR · FPGA 多游戏街机 V2

**Verilog FPGA arcade** · Three games on one Artix-7, with VGA output and ADXL362 tilt controls.

一块板，三款游戏。跑酷、飞行射击和重力迷宫共用按键、像素时钟与 VGA 输出。图形由硬件逐行生成，无需外接电脑运行游戏。

| 云桥疾行 | 星际防线 | 重力秘境 |
|:---:|:---:|:---:|
| ![跑酷](src/preview/01.png) | ![飞行射击](src/preview/02.png) | ![体感迷宫](src/preview/03.png) |

[观看 36 秒仿真视频](src/preview/arcade_demo.mp4) · [查看游戏菜单](src/preview/00.png)

**[下载完整工程 ZIP](https://github.com/Laurevia/nexys4ddr-fpga-arcade/archive/refs/heads/main.zip)** · [单独下载 BIT](https://github.com/Laurevia/nexys4ddr-fpga-arcade/raw/refs/heads/main/BIT/arcade.bit) · [中文学习手册](学习手册.md) · [引脚对照](docs/引脚对照表.csv)

## 直接上板

1. 准备 **Digilent Nexys 4 DDR**（`xc7a100tcsg324-1`）、USB 数据线、VGA 显示器和装有 Vivado 线缆驱动的电脑。仅在对应型号上使用此位流。
2. 全部拨码向下，连接 USB 编程口和 VGA，接通电源。在 Vivado 2019.2 打开 **Hardware Manager → Open Target → Auto Connect**。
3. 右击 `xc7a100t`，选 **Program Device**，指定 [`BIT/arcade.bit`](BIT/arcade.bit)，Debug probes file 留空。点 Program，完成后轻按 **CPU RESET**。无需重新综合。JTAG 下载断电失效，不写 Flash。

## 第一局怎么玩

菜单用左右键选择，中键 BTNC 开始。SW15 向上暂停，拨下继续。按 CPU RESET 返回菜单。数码管保持熄灭属于正常现象。

| 游戏 | 先试这个动作 | 对应源码 |
|---|---|---|
| 云桥疾行 | 提示条变橙时按上跳、按下滑行。左右换道或转弯 | [runner.v](src/rtl/runner.v) |
| 星际防线 | 方向键移动，自动射击。橙条满后按中键释放冲击波 | [space.v](src/rtl/space.v) |
| 重力秘境 | 等 LD8 亮后轻倾板卡，收齐 5 颗宝石再到右上出口。拨起 SW0 可改用方向键 | [maze.v](src/rtl/maze.v) |

想了解体感控制，先看 [ADXL362 采样](src/rtl/arcade_accel.v)，再跟到 [游戏核心](src/rtl/arcade_core.v) 和 [顶层](src/rtl/arcade_top.v)。手册还介绍了方向校准、图形 ROM 和碰撞检测。

## 打开工程与验证

完整解压到可写的短英文路径，如 `D:/FPGA/arcade/`，保留目录结构。双击 `00_Start.html` 可离线阅读带行号的源码和实验说明。

- **查看工程**　用 Vivado 2019.2（含 Artix-7 支持）打开 [`Vivado/arcade.xpr`](Vivado/arcade.xpr)。顶层为 `arcade_top`，图形初始化文件已附带。
- **没有板卡**　选择 Run Behavioral Simulation，检查控制台的 `ARCADE_SMOKE_PASS` 和 `passed = 1`。上面的演示来自 RTL 仿真。
- **重新生成**　在独立副本中打开 Vivado Tcl Console，切到项目根目录，关闭其他工程后执行 `source ./Build.tcl`。详见[学习手册](学习手册.md)及[历史实现报告](src/reports)。
- **扩展回归**　使用 Bash、Python 3 和 Icarus Verilog 12，在根目录运行 `bash src/tests/verify.sh`。最后应看到 `ARCADE_ALL_PASS`。

### 校验下载

首次打开 Vivado 前，在全新副本根目录执行 PowerShell 的 `./Verify.ps1` 或 Linux 的 `sha256sum --quiet -c SHA256SUMS.txt`。Vivado 打开后可能更新工程文件。

位流 SHA-256 为 `8347b2df80c93986c7326aa33c2c0c8327278c8607ce59959da93d6bba979ca9`。

## 许可

原创部分采用 [MIT](LICENSE)。使用时请保留版权及许可声明。[第三方文件说明](NOTICE.md)
