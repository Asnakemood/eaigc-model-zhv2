# 中文 A 轴分类器 · zhv2

E-AIGC 论文 AIGC 检测引擎使用的二分类判别模型 `zhv2` 完整权重镜像。`label=1` 表示 AI 生成，`label=0` 表示人类写作。

| 项目 | 说明 |
| --- | --- |
| 架构 | chinese-roberta-wwm-ext（BERT，12 层 / 768 隐层 / 词表 21,128） |
| 任务 | 单标签二分类（BertForSequenceClassification / RobertaForSequenceClassification） |
| 精度 | fp32 |
| 上游 | `yuchuantian/AIGC_detector_zhv2`（Apache-2.0） |
| 主仓 | [Asnakemood/eaigc](https://github.com/Asnakemood/eaigc)（[Gitee 镜像](https://gitee.com/asnakemood/eaigc)） |

## 为什么拆成分片？

GitHub 单文件上限 **100MB**，Gitee 个人版限制 **单文件 50MB、单仓库 500MB**（且 Git LFS 只对付费企业开放）。完整权重无法作为单个文件入库，因此按 40MiB 切片，附 `install.sh` 一键合并与校验，GitHub 与 Gitee 双端内容一致。

## 安装

```bash
git clone https://github.com/Asnakemood/eaigc-model-zhv2.git
# 国内访问 GitHub 较慢时可换用镜像：
# git clone https://gitee.com/asnakemood/eaigc-model-zhv2.git
cd eaigc-model-zhv2
./install.sh /path/to/eaigc/engine/models
```

脚本会合并分片、校验 sha256，并把配置与词表复制到 `models/zhv2/`。手动合并等价于：

```bash
mkdir -p /path/to/engine/models/zhv2
cat zhv2/pytorch_model.bin.part-* > /path/to/engine/models/zhv2/pytorch_model.bin
cp zhv2/*.json zhv2/vocab.* /path/to/engine/models/zhv2/   # env2 另有 merges.txt
sha256sum /path/to/engine/models/zhv2/pytorch_model.bin          # 对照下表
```

完整文件大小与 sha256：

| 项目 | 值 |
| --- | --- |
| 文件 | `pytorch_model.bin` |
| 大小 | 409,147,757 字节 |
| sha256 | `9daa1bc4c126dc950d07e4eaca7d636638e6fd0be28aae3dc2ab8073ac2b31b2` |
| 分片 | 10 片 × 40MiB（末片除外） |

每个分片与配置文件的校验值见 `SHA256SUMS`。

## 在 E-AIGC 中的位置

Core v1.4 默认加载的中文 A 轴分类器（`models/zhv2`）。引擎按 480 字窗口、240 字步长滑窗，取窗口概率的稳健均值，作为三轴融合中的 A 轴。

加载方式由 `engine/core_v2/engine.py` 的 `SlidingClassifier` 负责：`AutoTokenizer` + `AutoModelForSequenceClassification`，`local_files_only=True`，分类头取第 1 类（AI）概率。

## 训练与指标

在中文人 / 机配对语料上做二分类微调（HC3-Chinese 百科 / 开放问答 / 医疗 / 金融 / 法律 / 心理、中文维基正文、Lastde 样本、GitHub 中文 README），数据见主仓 `data/samples.jsonl`（20,900 条）。

主仓公布的长文指标（TPR 98.8% / FPR 4.2%）是 **A+B+C 三轴融合 + 长度分档**后的系统指标，不能单独归因于本模型。

## 许可与引用

- 本仓库权重与配置：**Apache-2.0**，版权归原作者 `yuchuantian`，此处为开源分发与复现便利而镜像。
- 上游基座：chinese-roberta-wwm-ext（BERT，12 层 / 768 隐层 / 词表 21,128）（Apache-2.0）。
- 训练语料含 HC3-Chinese 等 CC BY-SA 4.0 数据，语料许可见主仓 `data/LICENSE-DATA.md`。

```text
AIGC_detector_zhv2 (yuchuantian), Apache-2.0.
Mirrored for E-AIGC: https://github.com/Asnakemood/eaigc
```

## 局限

- 二分类判别器只回答「这段文字像不像模型生成」，不判断具体模型、不判断抄袭。
- 短文本、翻译稿、模板化写作误报更高；跨领域使用需重新校准阈值。
- 权重为 fp32，CPU 推理约 1.6GB 内存；批量检测请复用同一进程，不要每条请求重新加载。

主仓：https://github.com/Asnakemood/eaigc（Gitee 镜像：https://gitee.com/asnakemood/eaigc）
