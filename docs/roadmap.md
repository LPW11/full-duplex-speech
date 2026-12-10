# 研究生语音全双工（Full-Duplex Speech）科研学习路线

本路线面向**研究生科研与顶会论文产出**，以 **“跑通基线 → 量化评测 → 构造数据 → 消融发论文”** 为核心闭环，整体周期建议为 **6–9 个月**（可根据实验室算力与个人基础灵活调整）。

---

## 一、整体科研阶段总览

| 阶段 | 建议周期 | 核心目标 | 阶段性科研产出（Milestone） |
| :--- | :--- | :--- | :--- |
| **一、基础与核心组件** | 第 1–2 个月 | 补齐流式语音、Codec 与 LLM 推理底座 | 整理核心技术笔记，跑通流式 ASR + Codec 编解码实验 |
| **二、全双工核心与基线复现** | 第 3–4 个月 | 吃透双流/决策耳架构，部署开源基线 | 在实验室 GPU 跑通 1–2 个开源全双工模型，拆解延迟瓶颈 |
| **三、Benchmark 与量化评测** | 第 5 个月 | 建立统一的自动化评测脚手架 | 将基线接入开源 Benchmark，跑出完整基线分数与 Bad Case 集 |
| **四、双通道数据工程** | 第 6 个月 | 掌握真实语料处理与双通道合成管线 | 搭建自动化双通道数据合成/清洗脚本，产出小规模微调集 |
| **五、创新实验与论文投稿** | 第 7–9 个月 | 针对单一痛点改进模型并完成消融对比 | 完成主实验 + 消融实验 + 人工 MOS 评测，瞄准顶会投稿 |

---

## 二、六大科研模块：课程、课后实操与必读论文

### 模块一：基础储备（科研底座）
* **编程、深度学习与后训练**
  * **核心要求：** 熟练掌握 Python、PyTorch（含 `DeepSpeed` / `FSDP`）、Transformer 自回归机制及 SFT / DPO / RLHF 后训练方法。
  * **推荐课程：** Stanford **CS336**（*Language Modeling from Scratch*）；台大李宏毅《生成式 AI 导论》后训练部分。
  * **课后作业：**
    1. 参考 `nanoGPT`，手写一个带 KV-Cache 的最小自回归 Transformer 解码器。
    2. 使用 `TRL` 或 `LLaMA-Factory` 在单卡上用 LoRA 跑通一次标准的 SFT + DPO 微调流程。
  * **必读论文：** *Attention Is All You Need*；*Direct Preference Optimization (DPO)* (NeurIPS 2023)。
* **音频信号处理基础（DSP）**
  * **核心要求：** 掌握采样率、帧长/帧移、STFT、Log-Mel 频谱提取，理解帧长与算法固有延迟（Algorithmic Latency）的换算关系。
  * **推荐课程：** **Hugging Face Audio Course**；*Audio Signal Processing for Machine Learning* (Valerio Velardo)。
  * **课后作业：** 用 `torchaudio` 读取 16kHz 语音，手动实现加窗（Hann）、STFT、Log-Mel 提取，对比 20ms 与 80ms 帧长对时间分辨率和延迟的影响。

### 模块二：核心专业课（流式与原生语音视角）
* **流式语音识别（Streaming ASR）**
  * **核心要求：** 避开原生非流式的 Whisper，重点掌握 **Paraformer（流式版）**、**Zipformer** 与 **RNN-T** 的分块注意力（Chunk-based Attention）低延迟转写原理。
  * **推荐课程：** CMU **11-751**；台大李宏毅 **DLHLP** 语音识别专题。
  * **课后作业：** 克隆 `k2-fsa/icefall` 或 `FunASR`，编写脚本按 160ms/块模拟麦克风喂入音频，打印逐字吐出时间戳并计算首字延迟（TTFT）与实时率（RTF）。
  * **必读论文：** *Paraformer* (Interspeech 2022)；*Zipformer* (ICLR 2024)。
* **神经音频编解码器（Neural Audio Codec）**
  * **核心要求：** 掌握 **EnCodec、DAC、Mimi、SpeechTokenizer**，理解离散音频 Token 中语义（Semantic）与声学（Acoustic）信息的解耦。
  * **推荐课程：** 台大李宏毅 DLHLP 语音合成与 Speech Tokenizer 专题。
  * **课后作业：** 下载 **Mimi** 或 **EnCodec**，将 10 秒音频编码为离散 Token 再重建波形；分别仅保留第 1 层码本、前 4 层和全部码本进行听测对比。
  * **必读论文：** *EnCodec* (Meta)；*SpeechTokenizer* (ICLR 2024)；*Moshi* 论文中的 Mimi 架构章节。
* **大模型推理优化**
  * **核心要求：** 熟悉 **KV-Cache、PagedAttention** 及流式投机解码，理解双流并发下的显存管理与首包延迟优化。
  * **推荐课程：** MIT **6.5940**（LLM 推理加速章节）。
  * **课后作业：** 阅读 `vLLM` 或 `Moshi` 的 KV-Cache 分配逻辑，实测并绘制不同 Batch Size 与序列长度下的显存占用曲线。
  * **必读论文：** *PagedAttention (vLLM)* (SOSP 2023)。

### 模块三：全双工核心技术攻关
* **前端回声消除（AEC）与抗噪**
  * **核心要求：** 将 **WebRTC AEC3** 作为黑盒前端工具会调用即可；科研聚焦 **Neural AEC** 与**目标说话人提取（TSE / pVAD）**，解决嘈杂环境与旁人说话导致的误打断。
  * **课后作业：** 用 `webrtc-audio-processing` 或开源 Neural AEC 构造“扬声器回放 + 麦克风人声”混合音频，测试开启/关闭 AEC 对后端 VAD 误触发率的影响。
  * **必读论文：** *ICASSP AEC Challenge* 历年综述。
* **话轮控制、打断（Barge-in）与端到端架构**
  * **核心要求：** 掌握流式 VAD、语义句末预测（EOT）、VAP 以及“决策耳”（如 DuplexJev）机制；深入对比模块化级联与原生端到端双流架构的优劣。
  * **推荐资源：** Interspeech / ICASSP 近年 *Spoken Language Models* 专题 Tutorial。
  * **课后作业：** 克隆 `kyutai-labs/moshi`，精读 `moshi/models/lm.py` 中的 Temporal Transformer 与 Depth Transformer 前向代码，画出单步（80ms）双流对齐时序图。
  * **必读论文：**
    * *Moshi: a speech-text foundation model for real-time dialogue* (Défossez et al., 2024)
    * *Voice Activity Projection (VAP)* (Interspeech 2022)
    * *Reinforcement Learning Enhanced Full-Duplex Spoken Dialogue* (COLM 2025)

### 模块四：双通道数据工程（核心科研壁垒）
* **数据获取与构建三类管线：**
  1. **真实双通道语料：** Fisher、Switchboard、CANDOR、DuplexConv / SmoothConv 等。
  2. **播客/对话分离管线：** 类似 DuplexChat-Pipe，经说话人日志（Diarization）、语音分离与修复还原出“一人一轨”的双通道数据。
  3. **双通道合成数据管线：** 用文本 LLM 生成带抢话、附和、停顿标记的双人剧本 → 多音色 TTS 分别合成左右声道 → 按时间偏移量精确对齐混音并标注控制 Token（如 `[LISTEN]`、`[SPEAK]`、`[INTERRUPT]`）。
* **课后作业：**
  1. 用 `pyannote.audio` 对公开双人播客做说话人日志切分，统计重叠（Overlap）片段。
  2. 搭建自动化合成脚本，生成 100 组带精确时间戳标注的双通道抢话/附和 `.wav` 数据。
* **必读论文：** *ConversationalVoice* (arXiv:2609.08147)；*CANDOR Corpus* (2023)。

### 模块五：标准化 Benchmark 与量化评测体系
* **主流评测基准：** **Full-Duplex-Bench (v1 / v1.5 / v2 / v3)**、**HumDial-FDBench**。
* **核心汇报指标：**
  * **交互控制：** 打断响应延迟、误打断率（False Interruption Rate）、拒识准确率、轮次转换准确率。
  * **系统效率：** 首包延迟（TTFB）、实时率（RTF）。
  * **语音与内容质量：** 语义连贯性（LLM-as-a-Judge）、客观音质（UTMOS）及投稿前人工 MOS 听测。
* **课后作业：** 克隆 `DanielLin94144/Full-Duplex-Bench`，跑通 `v1_v1.5/` 离线评测脚本，并尝试运行 `v2/` 实时动态评测框架。
* **必读论文：** *Full-Duplex-Bench* (arXiv:2503.04721)；*Full-Duplex-Bench v1.5* (arXiv:2507.23159)；*Full-Duplex-Bench-v3* (arXiv:2604.04847)。

### 模块六：科研实践与论文产出闭环
1. **基线复现：** 部署 1–2 个开源全双工基线（如 `Moshi / PersonaPlex`、`MiniCPM-o`、`Freeze-Omni`、`Lychee-FD`）。
2. **摸底与归因：** 接入 Benchmark 跑出各细分场景基线分数，针对最薄弱的 1–2 个场景整理 20+ 样本的 Bad Case 归因报告。
3. **定向改进：** 结合模块四合成定向数据，或引入轻量化状态预测头 / 目标说话人特征 / RL 后训练进行微调。
4. **消融与投稿：** 完成主实验与消融实验对比，瞄准 **Interspeech、ICASSP、ACL、EMNLP、NeurIPS** 投稿。

---

## 三、第 1 个月周度学习与实操打卡表（每天约 3 小时）

> **执行建议：** 每周学习 6 天、周日机动/休息；每天按 **1 小时理论/论文 + 2 小时代码实操** 分配，所有代码统一归档至 `full-duplex-month1` 仓库。

### 第 1 周：音频信号基础（DSP）与 Transformer / KV-Cache 底座

| 天数 | 理论与论文（~1h） | 代码实操任务（~2h） | 当日验收标准 |
| :--- | :--- | :--- | :--- |
| **Day 1** | HF Audio Course：采样率、量化、帧长/帧移 | `torchaudio` 加载 16kHz 音频，手写 Hann 窗、STFT 与 Log-Mel 提取 | 输出 Mel 频谱图，理清张量维度 |
| **Day 2** | 理解时间-频率分辨率权衡与算法固有延迟 | 对比 20ms 与 80ms 帧长下的频谱差异与理论延迟 | 产出参数对比记录，明确 80ms 帧移意义 |
| **Day 3** | 复习 Transformer 自回归解码（CS336） | 参考 `nanoGPT`，手写极简 Decoder-only Transformer | 随机张量跑通自回归逐 Token 生成 |
| **Day 4** | 理解 KV-Cache 机制与显存增长规律 | 为极简模型加上 KV-Cache，对比开启前后耗时与输出一致性 | 输出完全对齐，长序列推理明显提速 |
| **Day 5** | 精读 DPO 核心目标函数 | 用 `LLaMA-Factory` 或 `TRL` 单卡跑通极小规模 LoRA SFT + DPO | 保存 LoRA 权重并记录显存峰值 |
| **Day 6** | 周复盘：梳理本周数学与报错问题 | 整理代码与笔记，提交至 `week1/` 目录 | 仓库包含可复现的 DSP 与 KV-Cache 脚本 |

### 第 2 周：流式语音识别（Streaming ASR）原理与分块推理

| 天数 | 理论与论文（~1h） | 代码实操任务（~2h） | 当日验收标准 |
| :--- | :--- | :--- | :--- |
| **Day 1** | 精读 *Paraformer* 论文（CIF 与非自回归解码） | 配置 `FunASR`，下载流式 Paraformer 跑通官方 Demo | 终端成功输出测试音频转写文本 |
| **Day 2** | 精读 *Zipformer* 论文（流式 Chunk Attention） | 浏览 `icefall` 流式推理代码，对比其与 FunASR 的分块方式 | 画出左上下文 + 当前块 + 右上下文示意图 |
| **Day 3** | 理解首字延迟（TTFT）与实时率（RTF） | 编写脚本将 `.wav` 按 160ms/块模拟麦克风喂给流式 ASR | 终端实现“边喂音频、边逐字吐出” |
| **Day 4** | 分析 Lookahead 对准确率与延迟的影响 | 脚本中加入高精度计时器，记录每块耗时、TTFT 与 RTF | 导出包含每块耗时的 CSV 日志 |
| **Day 5** | 了解麦克风输入中的静音切分痛点 | 接入 `Silero VAD`，测试长静音与短停顿下的切分表现 | 记录 3–5 个停顿误截断或高延迟案例 |
| **Day 6** | 周复盘：总结级联流式 ASR 延迟下限 | 整理 160ms / 320ms / 640ms 分块的延迟与字错率对比表 | 产出 `week2/` 实验报告与脚本 |

### 第 3 周：神经音频编解码器（Neural Audio Codec）与 Token 解耦

| 天数 | 理论与论文（~1h） | 代码实操任务（~2h） | 当日验收标准 |
| :--- | :--- | :--- | :--- |
| **Day 1** | 精读 *EnCodec*（RVQ 与因果卷积） | 跑通 EnCodec 编解码，打印离散 Token 矩阵 `[Codebooks, Frames]` | 成功重建波形并完成听测 |
| **Day 2** | 精读 *SpeechTokenizer*（语义/声学解耦） | 对比 RVQ 第 1 层与后续层分工，整理蒸馏解耦思路 | 完成 300 字内解耦 Codec 笔记 |
| **Day 3** | 精读 *Moshi* 中的 **Mimi** 章节（12.5Hz / 80ms） | 安装 `moshi` 依赖，单独抽取 Mimi 跑通流式编解码 | 音频成功转为 12.5Hz 离散 Token |
| **Day 4** | 理解码本数量对音质与序列长度的影响 | 消融实验：分别保留第 1 层、前 4 层、全部层重建波形 | 保存 3 组 `.wav` 并记录主观听测差异 |
| **Day 5** | 理解流式编解码器的 Streaming State 机制 | 将 Mimi 接入 80ms/160ms 分块脚本，实测单块编解码 RTF | 确认 Codec 耗时远小于帧移 |
| **Day 6** | 周复盘：打通波形到离散 Token 的完整认知 | 画出原始波形到 LLM 输入序列的完整维度变换图 | 提交 `week3/` 消融脚本与听测记录 |

### 第 4 周：LLM 推理优化与月度小项目整合

| 天数 | 理论与论文（~1h） | 代码实操任务（~2h） | 当日验收标准 |
| :--- | :--- | :--- | :--- |
| **Day 1** | 精读 *PagedAttention (vLLM)* 论文 | 阅读 MIT 6.5940 讲义，手算 7B 模型双流并发 KV-Cache 显存 | 手算公式与实测工具对照无误 |
| **Day 2** | 了解流式 Sliding Window 显存控制 | 编写压测脚本，测试不同 Batch Size 与序列长度的显存曲线 | 绘制显存占用与生成速度折线图 |
| **Day 3** | 预习 `kyutai-labs/moshi` 目录结构 | 阅读 `moshi/models/lm.py` 缓存管理函数，标注双流索引更新 | 输出带注释的核心代码阅读笔记 |
| **Day 4** | 设计“流式 ASR 前端” vs “Mimi 前端”延迟对比 | 用同一段 60 秒对话音频跑两套前端，记录完整耗时拆解 | 产出两套前端的耗时对比日志 |
| **Day 5** | 补齐前 3 周遗留 Bug 或未完成实验 | 完善 `full-duplex-month1` 仓库 README，汇总表格与图表 | 仓库结构清晰，支持一键复现 |
| **Day 6** | 月度复盘：评估实验室显存与下月基线选型 | 提前下载 Moshi / MiniCPM-o 代码与权重，完成环境预热 | 闭环第 1 个月，准备进入基线复现 |

### 第 1 个月核心实操里程碑 Checklist

- [ ] 完成 STFT / Log-Mel 提取脚本并对比 20ms vs 80ms 帧长延迟
- [ ] 手写带 KV-Cache 的极简自回归解码器并验证加速效果
- [ ] 单卡跑通 1 次最小规模 LoRA SFT + DPO 流程
- [ ] 部署流式 Paraformer / Zipformer 并实现 160ms 分块模拟喂入
- [ ] 产出不同 Chunk 大小下的首字延迟（TTFT）与 RTF 对比表
- [ ] 跑通 Mimi / EnCodec 编解码并完成分层码本重建听测对比
- [ ] 实测不同序列长度与 Batch Size 下的 LLM KV-Cache 显存曲线
- [ ] 整理 `full-duplex-month1` 仓库并预热下月全双工基线环境