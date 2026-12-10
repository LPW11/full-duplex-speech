# 科研进度与打卡追踪（PROGRESS）

> **当前阶段**：阶段一 · 第 1 个月（基础与核心组件）  
> **当前任务**：Week 1 Day 2（20ms vs 80ms 帧长对比与算法固有延迟分析）  
> **协作模式**：半引导留空（核心算法给框架与 `# TODO`，校验通过后过关）  
> **算力环境**：本地 Windows（轻量 DSP / 笔记） + AutoDL Linux GPU（微调 / 流式 ASR / Codec / 显存压测）

---

## 一、可选前置热身（2–3 天，按需勾选）

- [ ] **HF Audio Course Ch.1–2**（Colab `.ipynb`）：熟悉采样率、波形、频谱与 `torchaudio`
- [ ] **李宏毅 ML2023 HW2（Phoneme Classification）或 HW4（Speaker Identification）**：跑通 Baseline `.ipynb`，找回语音帧/Transformer 手感
- [ ] **AutoDL 首租联调**：跑通 SSH 免密登录 + VS Code Remote-SSH + `scripts/autodl_setup.sh`

---

## 二、第 1 个月核心实操里程碑 Checklist（8 大作业）

- [ ] **HW-1（W1 D1–2）**：手写 Hann 窗 / STFT / Log-Mel 提取，对比 `20ms` vs `80ms` 帧长频谱与理论延迟
- [ ] **HW-2（W1 D3–4）**：手写极简 Decoder-only Transformer + **KV-Cache**，验证输出一致性与长序列提速
- [ ] **HW-3（W1 D5）**：在 AutoDL 单卡跑通 1 次极小规模 **LoRA SFT + DPO**，保存权重并记录显存峰值
- [ ] **HW-4（W2 D1–4）**：部署流式 Paraformer / Zipformer，实现 `160ms/块` 模拟喂流，导出每块耗时 CSV、TTFT 与 RTF
- [ ] **HW-5（W2 D5–6）**：接入 `Silero VAD` 记录 3–5 个停顿/误截断 Bad Case，产出 `160/320/640ms` 分块对比表
- [ ] **HW-6（W3 D1–4）**：跑通 EnCodec 与 Mimi（12.5Hz / 80ms），完成第 1 层 / 前 4 层 / 全部码本重建与听测记录
- [ ] **HW-7（W3 D5–6）**：将 Mimi 接入 `80ms/160ms` 分块流式脚本实测 RTF，画出「波形 → Token → LLM」维度变换图
- [ ] **HW-8（W4 D1–6）**：手算并实测 7B KV-Cache 显存曲线；注释 `moshi/models/lm.py`；60s 对话对比「流式 ASR 前端」vs「Mimi 前端」延迟拆解

---

## 三、第 1 个月逐日打卡表

### Week 1：音频信号基础（DSP）与 Transformer / KV-Cache 底座
- [x] **W1-D1**：HF Audio Course 采样率/帧长/帧移 + 手写 Hann 窗、STFT、Log-Mel（已完成 `day1_stft_logmel.ipynb` 全部 4 项校验、`day1_spectrograms.png` 与因果对比实验）
- [ ] **W1-D2**：时间-频率分辨率与算法固有延迟 + 对比 `20ms` vs `80ms` 帧长
- [ ] **W1-D3**：复习 CS336 自回归解码 + 手写极简 Decoder-only Transformer
- [ ] **W1-D4**：KV-Cache 显存增长规律 + 加入 KV-Cache 并验证对齐与提速
- [ ] **W1-D5**：精读 DPO 目标函数 + AutoDL 单卡跑通极小规模 LoRA SFT + DPO
- [ ] **W1-D6**：周复盘 + 整理 `full-duplex-month1/week1/` 代码与笔记

### Week 2：流式语音识别（Streaming ASR）原理与分块推理
- [ ] **W2-D1**：精读 *Paraformer* + 配置 FunASR 跑通流式 Demo
- [ ] **W2-D2**：精读 *Zipformer* + 对比 `icefall` 与 FunASR 分块方式（画左右上下文图）
- [ ] **W2-D3**：理解 TTFT 与 RTF + 编写 `160ms/块` 模拟麦克风流式喂入脚本
- [ ] **W2-D4**：分析 Lookahead 权衡 + 高精度计时导出每块耗时 CSV
- [ ] **W2-D5**：静音切分痛点 + 接入 `Silero VAD` 记录 3–5 个 Bad Case
- [ ] **W2-D6**：周复盘 + 产出 `160/320/640ms` 分块延迟与字错率对比表

### Week 3：神经音频编解码器（Neural Audio Codec）与 Token 解耦
- [ ] **W3-D1**：精读 *EnCodec* + 跑通编解码打印 `[Codebooks, Frames]` 并听测
- [ ] **W3-D2**：精读 *SpeechTokenizer* + 300 字内语义/声学解耦笔记
- [ ] **W3-D3**：精读 *Moshi* 的 Mimi 章节 + 抽取 Mimi 跑通 12.5Hz 编解码
- [ ] **W3-D4**：码本数影响 + 保留第 1 层 / 前 4 层 / 全部层重建对比与听测
- [ ] **W3-D5**：Streaming State 机制 + Mimi `80ms/160ms` 分块实测单块 RTF
- [ ] **W3-D6**：周复盘 + 画出波形到 LLM 输入的完整维度变换图

### Week 4：LLM 推理优化与月度小项目整合
- [ ] **W4-D1**：精读 *PagedAttention* + 手算 7B 双流并发 KV-Cache 显存
- [ ] **W4-D2**：Sliding Window 显存控制 + 压测不同 Batch Size / 序列长度绘制曲线
- [ ] **W4-D3**：阅读 `kyutai-labs/moshi` 的 `moshi/models/lm.py` 缓存管理并输出注释笔记
- [ ] **W4-D4**：60 秒对话音频对比「流式 ASR 前端」vs「Mimi 前端」完整耗时拆解
- [ ] **W4-D5**：补齐遗留 Bug + 完善 `full-duplex-month1/README.md` 汇总表与图
- [ ] **W4-D6**：月度复盘 + 评估算力与基线选型，预热 Moshi / MiniCPM-o 环境

---

## 四、整体 5 阶段总览追踪

- [ ] **阶段一（第 1–2 个月）**：基础与核心组件（流式 ASR + Codec + LLM 推理底座）
- [ ] **阶段二（第 3–4 个月）**：全双工核心与基线复现（AEC / VAP / Moshi 等开源基线）
- [ ] **阶段三（第 5 个月）**：Benchmark 与量化评测（Full-Duplex-Bench 跑分 + Bad Case 归因集）
- [ ] **阶段四（第 6 个月）**：双通道数据工程（分离管线 + 合成管线 + 微调集）
- [ ] **阶段五（第 7–9 个月）**：创新实验、消融对比、人工 MOS 与顶会投稿

---

## 五、踩坑日志与 Bad Case 速记

| 日期 | 所属模块 | 问题描述 / Bad Case | 根因与解决办法 |
| :--- | :--- | :--- | :--- |
| 2026-12-10 | W1-D1（本地环境） | Miniconda 默认 `defaults` 频道报 `CondaToSNonInteractiveError`，且 `base` 为 Python 3.14 过新 | 使用 `--override-channels -c conda-forge` 创建 `fd-m1` (Python 3.10) + `uv pip` 装 CPU 版 `torch`/`torchaudio` |
| 2026-12-10 | W1-D1（DSP/Code Review） | ① IDE 误导 `sympy.tensor`；② `return` 写在 `assert`/`if f_max is None:` 之前导致保护成死代码；③ 算 `center=True` 未来泄露时误按 `3 帧 × 25ms = 75ms` | ① 删掉无用导包，直接对入参 `waveform.unfold`；② 实现代码放前置校验之后；③ `center=True` 仅右侧 `n_fft/2=200` 点跨入未来，实际偷看 `200/16000 = 12.5ms`（半个窗长） |
