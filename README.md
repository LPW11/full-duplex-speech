# Full-Duplex Speech Research

研究生语音全双工（Full-Duplex Speech）科研学习与实验仓库，目标闭环：**跑通基线 → 量化评测 → 构造数据 → 消融发论文**（6–9 个月）。

## 目录结构

```text
├── AGENTS.md                  # AI 协作规则与语音工程红线（半引导留空模式）
├── PROGRESS.md                # 进度追踪、第 1 个月 24 天打卡表与踩坑记录
├── docs/
│   └── roadmap.md             # 6–9 个月完整科研学习路线
├── scripts/
│   └── autodl_setup.sh        # AutoDL Linux GPU 上机初始化脚本（缓存定向至数据盘）
├── notes/
│   └── papers/                # 论文精读笔记、时序图与架构维度图
└── full-duplex-month1/        # 第 1 个月实操代码与实验结果
    ├── week1/                 # DSP（STFT/Log-Mel）、极简 Transformer + KV-Cache、LoRA SFT+DPO
    ├── week2/                 # 流式 ASR（FunASR/icefall）、160ms 分块喂流、Silero VAD
    ├── week3/                 # Neural Audio Codec（EnCodec / Mimi 12.5Hz）与码本消融
    └── week4/                 # 7B KV-Cache 显存曲线、Moshi 源码阅读、前端延迟对比
```

## 工作流（本地 Windows + AutoDL GPU 协同）

1. **本地 Windows**：阅读论文、整理笔记、写轻量 DSP/CPU 脚本，并通过 Git 与远端同步。
2. **AutoDL GPU 实例**：首次开机后克隆仓库至数据盘 `/root/autodl-tmp/` 并执行初始化脚本：
   ```bash
   source /etc/network_turbo
   mkdir -p /root/autodl-tmp/workspace && cd /root/autodl-tmp/workspace
   git clone https://github.com/LPW11/full-duplex-speech.git
   cd full-duplex-speech
   bash scripts/autodl_setup.sh
   ```
3. **Git 规范**：代码、`.ipynb`、CSV 指标日志、图表与笔记正常提交；模型权重、数据集与大批量音频仅保存在 `/root/autodl-tmp/`，不入库（详见 `.gitignore`）。
