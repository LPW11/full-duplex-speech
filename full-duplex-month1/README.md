# full-duplex-month1

第 1 个月核心基础与组件实操代码仓库，按周归档：

- `week1/`：音频信号处理（Hann 窗 / STFT / Log-Mel 20ms vs 80ms）、手写极简 Decoder + KV-Cache、单卡 LoRA SFT + DPO
- `week2/`：流式 ASR（FunASR Paraformer / icefall Zipformer）、160ms 分块模拟喂流、TTFT/RTF 日志、Silero VAD 切分测试
- `week3/`：神经音频编解码器（EnCodec / Mimi 12.5Hz）、码本分层消融与主观听测、流式分块 RTF
- `week4/`：7B KV-Cache 显存压测曲线、`moshi/models/lm.py` 注释笔记、流式 ASR 前端 vs Mimi 前端延迟拆解

> 如需提交少量听测对比音频样例，请放在对应周次的 `samples/` 目录下（如 `week3/samples/`），其余大音频文件与模型权重请保持在 `.gitignore` 规则外。
