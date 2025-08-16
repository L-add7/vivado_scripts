# vivado 脚本
## 文件结构
```
PRJ_DIR
├── Makefile
├── scripts
│   ├── audio
│   │   ├── archive
│   │   │   ├── Blocks.py
│   │   │   ├── musicxml_parser.py
│   │   │   ├── piano_scale_generator
│   │   │   ├── rom_generator
│   │   │   ├── synthesizer.py
│   │   │   └── synth.py
│   │   ├── audio_from_sim
│   │   ├── generate_sine_lut
│   │   ├── models
│   │   │   ├── lut.py
│   │   │   ├── nco.py
│   │   │   ├── synth.py
│   │   │   └── utils.py
│   │   ├── nco_reference
│   │   ├── piano
│   │   └── synth_reference
│   ├── elaborate.tcl
│   ├── hex_to_serial
│   ├── impl.tcl
│   ├── program.tcl
│   └── synth.tcl
├── sim
├── src
└── xdc
```
## 使用方法
1. 将rtl文件放入src文件夹 、 xdc文件放入xdc文件夹 、 sim文件放入sim文件夹
2. 修改运行综合布线使用的CPU核心数
![alt text](image-2.png)
3. 修改使用的板卡型号
![alt text](image.png)
4. 确定端口名是否正确
![alt text](image-1.png)
5. 执行 `make program`命令自动完成综合、布线、烧录，log在./build/syn 、./build/impl 查看

**NOTE:更改文件或者重新生成bit需要先`make clean`**

## Makefile 指令
`make setup` : 生成vivado运行的配置文件包括当前目录ABS_TOP、设计顶层TOP、FPGA板卡FPGA_PART、CPU核心数、RTL路径文件、约束路径文件
`make elaborate`:查看vivado elaborate功能生成的电路图
`make synth`：综合
`make impl`：布线
`make all`: 运行至生成bit之前
`make program`运行综合、布线、烧录
`make program-force`：只进行烧录
`make vivado`：开启vivado gui
`make clean`：清楚生成的内容