# Full-Duplex Speech Research Workspace Rules

本仓库用于研究生语音全双工（Full-Duplex Speech）6–9 个月科研学习与顶会论文产出（**跑通基线 → 量化评测 → 构造数据 → 消融发论文**）。总路线见 `docs/roadmap.md`，实时进度见 `PROGRESS.md`。

---

## 1. 协作模式：半引导留空（核心原则）

区分两类任务，严禁在学习型任务中“一口气全代写”：

1. **手写内化类任务**（如手写 Hann 窗 / STFT / Log-Mel、手写带 KV-Cache 的极简 Decoder、精读论文与核心源码画时序/维度图）：
   - 默认采用**半引导留空模式**：给出可运行的整体框架、接口签名、维度注释与自动校验脚本，将核心算法或关键公式对应的几行留空为 `# TODO(...)` 并附明确提示。
   - 用户补全后，进行严格 Code Review 并运行校验测试；仅当用户明确要求“直接给完整答案”时，才提供完整实现。
2. **工程提效类任务**（如环境脚本、流式模拟喂入脚手架、CSV/画图脚本、数据清洗与合成管线、Benchmark 适配、报错排查）：
   - 直接编写高质量、可复现的完整代码。
3. **每日验收门禁**：
   - 完成任何任务前，必须核对 `PROGRESS.md` 或 `docs/roadmap.md` 中对应的**验收标准**（如数值误差对齐、RTF/TTFT 日志落盘、图表或听测结论产出），通过后才标记完成。

---

## 2. 语音与全双工技术红线

1. **流式因果性红线**：
   - 所有流式 ASR、流式 Codec、VAD/VAP 与双流推理代码，**严禁引入未来帧泄露或非因果操作**（例如对整段音频做全局均值方差归一化、非因果对称 padding、偷看未来 chunk）。
   - 任何 Lookahead（右上下文）必须作为显式参数传入，并在延迟分析中计入算法固有延迟。
2. **音频张量显式契约**：
   - 所有音频与特征函数必须在 docstring 或类型注释中显式标明：
     - **采样率**（常见：`16kHz` DSP/ASR/VAD、`24kHz` Mimi/EnCodec、`48kHz` WebRTC）
     - **声道语义**（双通道固定约定：`ch0 = User`，`ch1 = System`）
     - **张量维度**（如 `[B, C, T]`、`[B, n_mels, Frames]`、`[B, Codebooks, Frames]`）
   - 严禁在函数内部做静默重采样；需要重采样时必须显式转换并提示。
3. **统一性能与延迟测量口径**：
   - 延迟拆解必须明确区分 **算法固有延迟**（帧长 / 帧移 / Chunk / Lookahead）与 **计算延迟**（单块前向耗时）。
   - GPU 测速（TTFT、TTFB、RTF、吞吐）与显存统计必须包含 **Warmup**，并在计时边界调用 `torch.cuda.synchronize()`；结果落盘为 CSV 时须记录 GPU 型号、精度（FP32/FP16/BF16）、Batch Size、Chunk Size。

---

## 3. 硬件分工与 AutoDL 协同规范

- **本地环境（Windows / PowerShell 5.1，配置较低）**：负责阅读论文、写笔记、维护 Git、轻量 DSP/CPU 脚本与 `.ipynb` 调试；PowerShell 命令避免使用 bash 专属语法（如 `&&`、`rm -rf`）。
- **远端算力（AutoDL Linux GPU，通过 SSH / VS Code Remote-SSH 连接）**：负责 LoRA 微调、流式 FunASR/icefall、Mimi/EnCodec、7B 显存压测及后续全双工基线与 Benchmark。
- **AutoDL 存储红线**：所有代码仓库、数据集、模型权重及缓存（`HF_HOME`、`TORCH_HOME`、`MODELSCOPE_CACHE`、`PIP_CACHE_DIR`）必须统一放在数据盘 `/root/autodl-tmp/` 下，避免撑爆 30GB 系统盘。初始化脚本见 `scripts/autodl_setup.sh`。

---

## 4. 进度同步、实验可复现与 Git 卫生

1. **会话起止同步**：开始学习或实验任务时先读取 `PROGRESS.md` 对齐当前进度；完成阶段性产出后同步更新 `PROGRESS.md` 的勾选状态与踩坑记录。
2. **实验产物标配**：对比或消融实验须固定随机种子，并落盘「关键参数 + 原始指标 CSV + 可视化图 + 简短结论/听测记录」。
3. **Bad Case 归因四要素**：记录任何 VAD/ASR/打断/音质 Bad Case 时，须包含「样例路径与时间戳、问题分类、根因推测、拟改进方向」。
4. **Git 大文件红线**：严禁提交模型权重（`.pt`/`.pth`/`.ckpt`/`.safetensors`/`.bin`）、大型数据集或批量音频（`.wav`/`.flac`/`.mp3`）。仅允许在 `*/samples/` 目录下提交极少数用于听测对比或回归测试的小音频样例（单文件尽量 < 2MB）。

---

## 5. 目录结构约定（精简版，随阶段扩展）

```text
├── AGENTS.md                  # 全局常驻规则（本文件）
├── PROGRESS.md                # 进度追踪、每日打卡与踩坑日志
├── docs/roadmap.md            # 6–9 个月完整科研路线
├── scripts/autodl_setup.sh    # AutoDL 上机环境与数据盘缓存初始化脚本
├── notes/papers/              # 论文精读笔记、架构与时序维度图
└── full-duplex-month1/        # 第 1 个月实操代码（week1 ~ week4）
```

> 后续进入第 3 个月（`baselines/`）、第 5 个月（`benchmarks/`）、第 6 个月（`data_pipeline/`）时，再按需在对应子目录下补充局部 `AGENTS.md`。
