# 审稿后修订与升档计划（2026-11-03）

**状态：** 计划，尚未冻结任何卡片，尚未运行任何实验。
**依据：** 2026-11-03 对 `paper/main.tex`（2026-10-27 版）的 ARR 式审稿：Soundness 4 / Excitement 3.5 / Overall 4（conference）/ Reproducibility 3。
**目标：** 下一版从"可接收的主会论文"升到"主会前列、可被提名"的档次。
**原则：** 沿用 AGENTS.md。每个实验先用 `research/EXPERIMENT_CARD_TEMPLATE.md` 冻结卡片再跑；失败如实写进表 7；不改历史数字；同时不超过 4 卡（用户 2026-10-23）。

---

## 0. 档次的定义：现在的论文缺什么

对照同一细分领域已接收的论文（Zhou, Frank & McCoy NAACL 2025；Hanna & Mueller NAACL 2025；Amouyal et al. ACL 2025；Jumelet et al. 2024），现在的论文在**规模、材料、控制、预注册**上已经超过平均水平。差距不在"更多"，而在四点：

| 维度 | 现状 | 升档后 |
|---|---|---|
| 机制证据的强度 | 只有**必要性**（替换 NP 状态→残留消失）；"role" 方向干预只在 3/7 模型优于随机 | **必要 + 充分**（植入 NP 状态→残留出现），加读取它的注意力头 |
| 异质性的处理 | 用"N of M 模型"与随机效应合并值掩盖了 ρ_NP 0.65→0.01、ρ_MC 0.74→1.9 的跨规模变化 | 把异质性写成**规模规律**：越大的模型越完全依赖陈旧状态 |
| 承诺（commitment）的因果证据 | 只有句族间相关；E014 操纵检查失败；预测变量混有逗号期望 | 句族内**动词替换**操纵 + 拆开的预测变量 |
| "so what" | 第 7 节（被纠正的陈述）材料模板化、机制结论分裂 | 要么压缩成边界一段，要么用非模板材料加固；另加**训练动态**和（可选）**人类预测检验** |

目标分数：Soundness 4.5、Excitement 4、Overall 4.5。

---

## 1. 审稿弱点 → 对策总表

| # | 弱点（审稿原文要点） | 免 GPU 对策 | 需新实验 | 优先级 |
|---|---|---|---|---|
| W1 | "role information" 超出证据：方向干预 3/7；探针只证可解码 | 摘要、贡献 (3)、§6 措辞降为 "information specific to the object analysis"；把同语境 donor（70–111%）前置 | **E018 植入（充分性）**、**E022 读者头** | 高 |
| W2 | 被动对照在最强模型中占残留一半（70B 0.45，Qwen2.5-7B >0.5），与"需要可作宾语的 NP"冲突 | 摘要与 §9 明确限定；§4 的 pass 段扩写 | **E019 被动句机制**：pass 残留是否同样从 NP 状态读出；残留是否随 NP 表征的 object-ness 单调 | 高 |
| W3 | commitment 预测变量 log P(the) − log P(,) 混有逗号期望；预注册 (iii) 失败后事后重释 | **C5** 拆成宾语部分与逗号部分，重跑斜率；主文如实报告拆分和 E009 作为判别实验 | **E020 动词替换**（句族内因果操纵，替代 E014） | 高 |
| W4 | 合并值与跨模型计数掩盖异质性：ρ_MC≈1.9；22 个模型非独立（家族聚类）；NP/S 仅 0.03 nats | **C2** 家族聚类统计；**C3** NP/S 比值；**C4** ρ_MC 按模型报告 | **E021 patching 规模扩展**（把异质性变成规律） | 高 |
| W5 | 第 7 节分量与证据不符：模板材料、6 对 3 的机制、附录只列 8 模型 | **C1** 补第 9 模型；摘要去掉 "same persistence" | **E025**（二选一：压缩降级 / 非模板材料加固） | 中 |
| W6 | 附录 D 正文 6/15、9/15 与表 7 的 7/17、11/17 矛盾 | **C1** 改正文（表 7 是对的，见 E005 README） | 无 | 必改 |
| W7 | 无代码、材料、分数、预注册记录的发布声明 | **C6** 匿名仓库 + 声明 | 无 | 必改 |
| W8 | 密度过高；图 5 在附录；"N of M" 串 | **C7** 图 5 入主文；预测—结果总表入主文；第 7 节压缩 | 无 | 必改 |
| DA | 反方：残留在因果 transformer 里近乎架构必然；新证据只是"读旧状态而非重算状态" | **C8** §9 正面写出并回应 | E018 + E021 + E023 是实质回应 | 高 |

---

## 2. 实验遗产盘点（E001–E017）

### 2.1 已确立的结论（按论文主张归类）

| 主张 | 证据 | 强度 | 在论文中 |
|---|---|---|---|
| C1 残留存在、需要被允许的宾语分析 | E002 发现集 22/22；E005 held-out 22/22；E003/E010 Christianson 24/24；E009 nom 22/22；E011 pass 中位数比 0.12；E012 生成 11–12/12；E017 NP/S 19/22（0.03 nats） | 强；pass 在大模型中的例外是软肋 | §4 |
| C2 同一 prime 有相反的第二种力 | E002/E005 error 斜率 S 上 21/22；E006 句族内因果 3/3（预测为零的 2 个为零）；E010 前瞻 16/16、14/16；E008 MV/RR 6/9；E007 NP/S 无 | 误差力因果；承诺力仅相关（E014 失败） | §5 |
| C3 残留从消歧前的 NP 状态读出，适应从主句状态读出 | E013 ρ_NP 0.01–0.71，ρ_MC 0.74–1.94，9 模型；E013b 无逗号 donor、深度；E016 同语境 donor 70–111%、NB donor、探针 0.96–0.99、方向干预 26–69% vs 随机 7–24%；E016b 逗号匹配方向仅 3/7 | 必要性强；"role" 弱 | §6 |
| C4 被纠正的陈述持续影响 | E015 8/9（0.6–2.3 nats）；重编码不去除 0/9；E015b knockout 6/9 后位承载、3/9 直接读取 | 现象稳；机制分裂；材料模板化 | §7 |
| M 范式迁移需控制标点 | E012 原始统计量 4/12 为正；自写 GP 句最高 29%；去除后 12/12 为正；ρ=−0.82 | 强、有用 | §8 |
| M' QA 式 lingering 与残留不相关 | E003 10/10，信度 .77–.98；E003c 顺序效应不稳定 | 稳 | §8 |

### 2.2 可复用资产

**材料（`data/gp_behavior/derived/`）：** NP/Z 发现集 93 族（`npz_prime_families_v1`）、held-out 48 族、不及物控制、Christianson 54 族（含长度 × 合理性 × CTL/REORD）、NP/S 64 族、MV/RR 64 族、E006 续写变体（每族 4–8 个消歧 surprisal 不同的续写）、E014 五种语境 × 87 族、E015 200 条纠正陈述。

**代码：**
- `research/tools/lmscore.py`、`prime_run.py`、`prime_analysis.py`：评分与两路 bootstrap；`transitivity.py`：动词及物性估计（E020 可直接用）。
- `E013/run.py`：残差流 NP 替换 + KV 混合（span none/NP/MC/both；donor CUE/NB；`--from_layers` 深度）。改成 recipient=CUE、donor=GP 即为 E018 植入。
- `E016/run.py`：hook 式编辑（SAME/NBD/ROLE/RAND 单元；`--obj/--subj` 选条件）。ROLE 反向即为方向级植入。
- `E015/run_knockout.py`：4D 注意力掩码按 query–key 对封锁（所有层与头）。按头封锁需要新代码（见 E022）。
- `E012`：vLLM 采样 + POS 规则编码（gold 99.7%）。
- `research/analysis/`：论文图表、item slopes、`review_checks.py`（nom-on-L、generic uncertainty、联合 bootstrap、自写 GP 句）。
- `research/tools/gpu_queue.sh`：4 卡队列。

**算力经验（results/gp/*/meta.json）：** E013 单模型 7 min（Pythia-1.4B）到 60 min（8B fp32）、127 min（32B bf16，双卡）、37 min（70B bf16）；E016 30–60 min；knockout 5–36 min。**整套新 patching 实验在 10 个模型上约 2–3 GPU 日。**

**已缓存模型（本机 HF cache）：** Pythia 160M/410M/1B/1.4B/2.8B（410M 有 8 个中间 checkpoint，1.4B 和 2.8B 各 2 个）、GPT-2、Llama-3.2-1B/3B、Llama-3.1-8B(-Instruct)、Llama-2-7B、Mistral-7B-v0.3、Mistral-Small-24B-Instruct、Gemma-2-2B/9B、Gemma-3-1B-pt/4B-it/12B-it、Qwen3 0.6B–32B、Qwen3-30B-A3B、Qwen3.5 2B/4B/9B/27B、gpt-neox-20b。Qwen2.5 系列与 Llama-3.1-70B 在 fvcrc21 本地盘（见 gpu-budget 记忆）。

### 2.3 未闭合的洞

1. 残留的**充分性**从未检验（只做过去除）。
2. 承诺力没有句族内因果操纵（E014 的 K0 失败）。
3. 被动残留在大模型中的来源未定（E016 P5 跨模型 ρ=0.14，但没做过句族内分析）。
4. 读取旧状态的**注意力头**未定位；与真宾语 prime 的读取是否同一机制未知。
5. patching 只有 9 模型，规模趋势是事后观察。
6. 两种痕迹是否**可加**（E013 的 both 单元只在部分模型有）。
7. 两种痕迹在**训练过程**中是否分离出现。
8. 推导出的人类预测未检验。

---

## 3. 新实验安排

### Tier C：免 GPU 或近乎免 GPU 的重分析（第 1 周，必做）

| ID | 内容 | 产出 | 回应 |
|---|---|---|---|
| C1 | 附录 D 正文改为 7/17、11/17；附录 G 补 Qwen2.5-7B-Instruct 的 knockout 比例（注明 R<0 使比值不可解释） | 附录修订 | W5, W6 |
| C2 | 每个"N of M"补**家族聚类**：7 个家族（GPT-2、Pythia、Llama、Mistral、Gemma、Qwen2.5、Qwen3）级别的符号检验；主要对比加 model-family 随机截距的混合模型 | 附录表 + 主文措辞 "N of M models from F of 7 families" | W4 |
| C3 | E017 报告 r = A/A^tb 每模型与中位数 | §4 一句 + 附录 | W4 |
| C4 | ρ_MC 按模型入主文；用 E013 both 单元说明大模型主句状态在 L 上也承载适应 | §6 一段 | W4 |
| C5 | 重新对 93+48 个 prime 前缀在动词处取完整 next-token 分布（22 模型，秒级），把 commitment 拆成**宾语部分**（NP 起始 token 的对数几率）与**逗号部分**；重跑图 5 的斜率，报告哪一部分承载句族间关系 | 图 5 的新版本 + §5 的如实叙述 | W3 |
| C6 | 匿名仓库（代码、材料、分数 manifest、带日期的卡片）；论文脚注 | 可复现性 3→4 | W7 |
| C7 | 图 5 入主文；"预测—结果"总表入主文；第 7 节压缩到 0.5 页 | 结构 | W8 |
| C8 | §9 增加 "Is the residue architecturally guaranteed?" 一段（见 §4.4） | 修辞 | DA |

### Tier A：直接回应弱点的新实验

#### E018 植入：陈旧 NP 状态是否**充分**（回应 W1、DA）

- **问题：** 把 GP（=TB，二者 NP 状态按构造相同）的 NP 状态植入 CUE prime（逗号已把 NP 定为主语），后续文本是否表现出残留？
- **设计：** 在 `E013/run.py` 加 recipient/donor 对 (CUE←GP)、(NC←NB)；目标读取 NP span 的反事实 K/V。定义 ρ_impl = [(CUE←GP − CUE) − (NC←NB − NC)] / A_L，第二项扣除"把无逗号状态植入有逗号语境"的标点效应。再加深度版本（只植入下半层）和方向版本（E016b 的逗号匹配 role 方向反向移动，随机方向对照）。
- **模型：** E013 的 9 个。
- **冻结预测：** P1 ρ_impl 区间 >0 在 9/9，≥0.5 在多数；P2 跨模型 ρ_impl 与 (1 − ρ_NP) 正相关（互补：移除多少就能植入多少）；P3 方向级植入 > 随机方向在多数模型（若与 E016b 一致地失败，则说明分析分布在多个方向上，和去除结果互证）。
- **解释：** P1 成立 → 机制主张从"必要"升为"必要且充分"，论文可写 "replacing these states removes the residue and implanting them creates it"。P1 失败 → 残留需要 NP 状态与后续位置共同作用，仍是可发表的边界结论，主张留在必要性。
- **成本：** ≈ E013，约 1 GPU 日。

#### E019 被动句残留的来源：残留是否随 NP 表征的 object-ness 单调（回应 W2）

- **问题：** 大模型中 pass prime 的残留，是否与 GP 残留同一载体（NP 状态），且是否可由 NP 表征的 object-ness 统一预测？
- **设计：**
  1. 对 pass prime 做 NP patching（donor：pass 的逗号版本 *While the man was hunted, the deer ran…*；控制对同 E013），得 ρ_NP^pass。模型：E011 中 pass 残留显著为正的 4 个（Qwen2.5-7B、Llama-3.1-8B-Instruct、Mistral-7B、Llama-3.1-70B）。
  2. 用 E016b 的逗号匹配探针，在每个 prime 族的 NP 上取 P(object)，四种 prime（gp、pass、nom、nb）都取。**句族内、模型内**回归：A_family ~ P(object | NP states)，对 gp 和 pass 分别做，再把四种 prime 合并做一条曲线。
- **冻结预测：** Q1 ρ_NP^pass ≤ 0.5 在 4/4（pass 残留也从 NP 状态读出）；Q2 模型内 Spearman(A_pass, P_object) > 0 在多数模型；Q3 合并四种 prime 后，P(object) 预测残留的 R² 高于"是否语法允许宾语"这一二值变量。
- **解释：** 成立 → W2 从弱点变成统一主张："残留与 NP 表征有多像宾语成正比，语法是否允许只通过表征起作用"，Tabor 2004 的局部连贯成为同一机制的人类对应。失败 → 保留现有 Tabor 式解释并在摘要限定。
- **成本：** patching 4 模型 ≈ 3 GPU 小时；探针分钟级。

#### E020 承诺的句族内因果操纵 v2：动词替换（回应 W3；替代失败的 E014）

- **问题：** 固定 NP 与主句、只换歧义动词的及物偏好，残留是否随承诺上升？
- **为什么不是 E014 的语境法：** E014 的语境改的是 NP 特异的 garden-path 强度，没有改动词处的及物期望（K0 0/11）。动词替换直接改动词处的期望，操纵检查几乎必然通过。
- **材料：** 93 发现族，每族 4–6 个可选及物动词变体（如 hunted / chased / watched / followed / fed / photographed），要求：(a) 与主语、NP 的搭配合理；(b) 及物偏好跨度 ≥ 1 nat（用 `transitivity.py` 的语料估计预筛，用被测模型的动词处分布事后记录）；(c) 不与主句内容词重复。生成：Qwen3-32B 按固定指令生成候选 → 规则过滤 → 按 `research/DATA_ASSISTED_REVIEW.md` 做分层抽样人工复核。NB/NC 用该族原有不及物动词（跨变体共享）。
- **测量：** 每变体 k：A_k = (GP_k − NB) − (CUE_k − NC)；预测变量：commitment 宾语部分（C5 定义）、逗号部分、error（消歧词 surprisal）、合理性协变量（由非被测模型评分）、探针 P(object | NP_k)。
- **分析：** A_L,k ~ commitment_obj + error + 家族固定效应；家族聚类 SE。
- **冻结预测：** K0 变体间 commitment_obj 跨度 ≥ 1 nat 在 ≥ 70% 族；K1 句族内 commitment_obj 系数 >0 在多数模型（区间 >0 ≥ 半数）；K2 error 系数在 A_S 上 <0（复现 E006）；K3 控制宾语部分后逗号部分在句族内无效应（直接回应 W3）；K4 探针 P(object) 作为预测变量时 K1 仍成立。
- **解释：** K1 成立 → "residual activation scales with how strongly the analysis was built" 升为因果。K1 失败而 K0 成立 → 论文改口径为"between-item correlate"，两种力的主张改由 E013 + E006 支撑。
- **成本：** 每模型 ≈ 93 × 5 × 4 primes × ~80 targets ≈ 150k 对，与 E002 同量级；10 模型（含 32B、70B）≈ 1–2 GPU 日；材料制作 1 周。

#### E021 patching 的规模扩展：把异质性写成规律（回应 W4）

- **问题：** ρ_NP 随规模下降、ρ_MC 随规模上升，是不是规律？
- **设计：** E013 原样扩到已缓存的 Gemma-2-9B、Gemma-3-12B-it、Qwen3-14B、Qwen3-32B、Mistral-Small-24B-Instruct、Qwen3.5-27B、Qwen3-30B-A3B（MoE 需先验证 KV 混合代码）、Llama-3.2-1B、Qwen3-1.7B-Base。尚未在发现集评分的模型先跑 E002（便宜）。>14B 用 bf16（E016 已验证 |Δρ| ≤ 0.007）。
- **冻结预测：** S1 ρ_NP 与 log 参数量的 Spearman ≤ −0.5（≥ 16 模型）；S2 ρ_MC 与 log 参数量 Spearman ≥ 0.5；S3 指令微调无系统差异（探索）。
- **解释：** 成立 → §6 新增 "With scale, later text relies almost entirely on the stale states, and the main-clause states carry a growing adaptation"，是可解释性读者最关心的规模规律。失败 → 透明报告异质性（C4）。
- **成本：** 9 模型 × 0.5–2 h ≈ 1.5 GPU 日。

#### E022 读者头：谁在读陈旧状态（回应 W1；机制升档）

- **问题：** 残留由哪些注意力头从 prime 的 NP 位置读出？它们是否就是在 TB prime 中读取真宾语的头？
- **方法：** 两阶段。(1) attribution patching（梯度近似）对每个 (层, 头) 在目标句位置对 prime NP 的读取做归因排序；(2) 对前 k 个头做精确的头级 KV/输出 patching（Wang et al. 2023 式），累积去除；对照：随机 k 头、TB prime 上同样的头、induction score（Olsson et al. 2022）。
- **模型：** Llama-3.2-3B、Llama-3.1-8B-Instruct、Qwen2.5-7B、Mistral-7B（fp32）。目标用 E006 的 45 族子集。
- **冻结预测：** H1 前 5% 的头累积去除 ≥ 50% 残留（3/4 模型）；H2 这些头与承载 A^tb 的头 Jaccard ≥ 0.5（同一机制读真实与被放弃的分析）；H3（探索）读者头的 induction score 分布。
- **成本：** 新代码 2–3 天；每模型约 1 GPU 日。
- **是否必做：** 不是最小集的一部分，但它是把论文从"patching 定位"提到"机制回路"的那一步。

### Tier B：升档实验

#### E023 训练动态：两种痕迹在训练中何时出现（新证据类型）

- **问题：** 残留和适应是否在训练的不同阶段出现？
- **设计：** Pythia-410M（已有 8 个 step）、1.4B、2.8B 各取约 12 个 checkpoint（512、1k、2k、4k、8k、16k、32k、64k、100k、128k、143k；需下载 1.4B/2.8B 各约 9 个，总计约 60 GB，**需用户授权下载**）。每个 checkpoint 跑 E002 的 L/S 与斜率、NB−NC 逗号适应、E013 的 ρ_NP。
- **冻结预测：** D1 A_L > 0 的出现早于 S 上 error 斜率 <0 的出现（残留随宾语附着能力一起出现，适应随上下文适应能力出现）；D2 一旦 A_L > 0，ρ_NP 即 < 1（读旧状态从一开始就是读取方式）；D3 error 斜率的出现与 NB−NC 逗号适应的出现同步。
- **解释：** 成立 → 第三类证据（发育分离）支持两种痕迹来源不同，且把 "residual activation 是架构必然" 转为可检验的发育主张。
- **成本：** 小模型，≈ 2 GPU 日；主要成本是下载。

#### E024 两种痕迹的可加分解（基本免 GPU）

- 用 E013 的 none/NP/MC/both 四个单元，定义 R = A − A^{NP←}，D = A − A^{MC←}，检验 A^{both} ≈ A − R − D 在 L 与 S 上。缺 both 单元的模型补跑（分钟到小时级）。产出：一张两分量图（每模型 R、D 在 L 与 S 上的符号与大小），替代现在的文字串。
- **冻结预测：** 可加性误差中位数 < 0.1 A 在多数模型。

#### E025 第 7 节：二选一

- **选项 (i) 压缩：** 合并进 "Boundaries and extensions" 一节（NP/S、MV/RR、被纠正的陈述各一段），摘要只留一句。推荐在不做 (ii) 时采用。
- **选项 (ii) 加固（若要在摘要中保留 "beyond syntax"）：** 100 条**非模板**纠正材料（真实对话自我更正、新闻更正、维基修订，经审核）；第二种探针（生成式复述）；指令模型加 chat template 版本；补齐 9 模型 knockout；预测：持续 ≥ 6/9，载体模式复现。成本：1 周材料 + 0.5 GPU 日。

#### H1 人类预测检验（可选，需用户决定；不占 GPU）

- 论文已推导出人类预测："固定 GP 前缀、只变续写的消歧 surprisal，residual activation 预测后续 GP 理解不变，error-driven 预测更多适应"。
- 设计：E006 变体中人类可读的子集（高/低 surprisal 续写 × 固定前缀），后接 GP 目标句的自定步速阅读或补全；Prolific n ≈ 120；需伦理审查。
- 价值：LM 推导的预测在人类上验证，论文档次质变（认知科学 + NLP）；若预算或时间不允许，保留为 Discussion 的明确预测即可。

---

## 4. 写作与修辞

### 4.1 新的论文骨架（8 页预算）

| 节 | 页 | 内容变化 |
|---|---|---|
| 1 Introduction | 1.0 | 贡献句改为三条主张 + 一条方法点；贡献 (3) 用 "necessary and sufficient"（若 E018 成立）；贡献 (4) 降为边界与方法 |
| 2 Related Work | 0.6 | 压缩；补 Geva 2023、Wang 2023、Cheng et al. 2026（Contextual Drag）、NeurIPS 2026 "Clarification Is Not Correction"、Baitalik & Datta 2026（句内恢复，以示区别） |
| 3 Setup | 1.0 | 不变；加一句发布声明 |
| 4 The abandoned analysis persists | 1.2 | pass 段扩写并引 E019；NP/S 给比值；"N of M models from F families" |
| 5 Two traces with opposite signs | 1.2 | 图 5 入主文；C5 的拆分如实报告；E020 的句族内因果结果；E006 保留 |
| 6 Where each trace lives | 1.8 | 去除（E013）→ 植入（E018）→ 深度 → 规模规律（E021）→ 读者头（E022）→ 可加分解图（E024）；探针与方向干预作为"分布在多个方向"的支撑 |
| 7 Boundaries and extensions | 0.5 | NP/S、MV/RR、被纠正的陈述（压缩或加固版） |
| 8 Transferring the human paradigm | 0.6 | 不变 |
| 9 Discussion | 0.5 | 正面写反方论证并回应；人类预测；训练动态一句（若 E023 成立） |

### 4.2 关键句的改写方向

- **摘要机制句：** 现在是 "Later text reads the residue from the role information in the noun phrase's states…"。改为 "Later text reads the residue from the noun phrase's states, which were computed under the object analysis before the disambiguation: replacing them with states computed under the subject analysis removes the residue, and implanting them into a comma-disambiguated sentence creates it. With scale, later text relies almost entirely on these stale states."（后半句依 E018/E021 结果取舍）
- **摘要 NP/S：** "and, much more weakly, for a second type of garden path"。
- **摘要 pass 限定：** 在 "controls that rule out punctuation, verb bias and local string overlap" 后加 "in all but the largest models, where a locally computed object reading leaves a trace of its own that the same states carry"（依 E019）。
- **摘要第 7 节：** "Overridden statements persist as well, though through model-dependent routes."
- **贡献 (3)：** "We show by activation patching that the noun-phrase states computed before the disambiguation are necessary and sufficient for the residue, that a punctuation-independent linear probe reads the object analysis from them, and that the information is distributed over more than one direction."
- **§5 预测变量：** 直接写 "Our between-family predictor of commitment contains an object part and a comma part; the object part carries the relation (C5), and the case-disambiguated contrast of §4 shows the relation without punctuation."
- **§6 ρ_MC：** "Replacing the main-clause states leaves the residue intact in models up to 8B and nearly doubles it in the 32B and 70B models, because those states also carry an adaptation that offsets the residue on L (E024)."

### 4.3 图表方案

- 图 2（残留）保留；加家族色块或家族级汇总。
- 图 3 改为三栏：去除 ρ_NP、植入 ρ_impl、ρ 对 log 参数量（E021）。
- 新图：两分量图（E024）。
- 图 5 入主文，缩成一栏。
- 主文新表：主张 × 预注册预测 × 结果（每行一个实验，★标失败），替代现在散落的计数。
- 附录新表：家族聚类统计（C2）。

### 4.4 预先回应反方论证（§9 一段）

要写的内容："A reader may object that the residue is architecturally guaranteed: the noun phrase's states are, by construction, identical to those of a transitive sentence, and any in-context copying mechanism will read them. Three results argue otherwise. First, later text could have read the recomputed main-clause states, and small models partly do (ρ_NP up to 0.7); only with scale does the reading concentrate on the stale states. Second, the states are necessary and sufficient (E013, E018), so the residue is a property of what is read, not of what is stored. Third, the resolved analysis is read from a different place and scales with a different quantity, so the architecture leaves both analyses in the context and the balance between them is learned." 若 E023 成立再加发育证据。

### 4.5 引用补充

Geva et al. 2023（attention knockout）；Wang et al. 2023（path patching）；Olsson et al. 2022（induction heads，若做 E022）；Cheng, Zhu, Zhao & Arora 2026（Contextual Drag, arXiv 2602.04288）；"Clarification Is Not Correction"（NeurIPS 2026）；Baitalik & Datta 2026（ACL SRW，句内恢复）。

---

## 5. 顺序、预算与决策点

| 周 | 工作 | GPU |
|---|---|---|
| 1 | Tier C 全部；冻结 E018、E019、E021 卡片；E020 材料生成与审核开始 | ≈ 0 |
| 2–3 | E018、E019、E021 运行（共享 E013 代码路径）；E024 补跑 | ≈ 4 GPU 日 |
| 3–4 | E020 评分；E022 代码与 4 模型运行 | ≈ 5 GPU 日 |
| 4–5 | E023（下载授权后）；E025 所选方案 | ≈ 2.5 GPU 日 |
| 5–6 | 按 §4 重写论文；图表重做 | 0 |
| 7 | 模拟审稿第二轮；投稿版 | 0 |

4 卡同时跑，总 GPU 日 ≈ 12，日历时间约 7 周，与"不急、慢慢来"一致。

**决策点：**
- E018 失败 → 机制主张留在必要性；§6 不写 "sufficient"；E022 优先级下降。
- E020 K0 通过但 K1 失败 → "scales with commitment" 改为句族间相关；两种力的主张改由 E013 + E006 支撑；摘要相应改写。
- E021 无趋势 → 只做 C4 的透明报告。
- E019 Q2 失败 → 保留 Tabor 式解释，摘要限定。
- H1 是否做：用户决定；不影响其他部分。

**不做的事：** 不重跑 E014；不再扩行为面板模型数（24 已够）；NP/S 不再追加实验（只补比值）；不为第 7 节扩大到新任务族。

---

## 6. 最小可行集（若资源或时间收紧）

Tier C 全部 + E018 + E021 + E020（约 3 周、6 GPU 日）。这足以回应 W1–W4、W6–W8，把 Soundness 稳到 4.5，Overall 到 4–4.5。E019、E022、E023、E025(ii)、H1 是把 Excitement 从 3.5 推到 4 的部分。
