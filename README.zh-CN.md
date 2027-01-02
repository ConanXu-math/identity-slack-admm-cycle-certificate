# 直接三块 ADMM 的不收敛反例

[English](README.md) · **简体中文** · [复现说明](docs/REPRODUCIBILITY.md) · [Lean 证明](supplement/README.md) · [引用信息](CITATION.cff)

本仓库收录 Kenan Xu 与 Xiangfeng Wang 关于非负松弛变量三块 ADMM 的研究程序，配套期刊稿 *AI-Assisted Discovery of Counterexamples for Direct Three-Block ADMM with an Identity Third Constraint Block*。

**预先给定任意正相对乘子步长，都可以构造一个强凸二次规划，使直接三块 ADMM 的迭代序列有界但不收敛。** 两个 Hessian 矩阵可以随步长改变。若先固定满足命题 3.1 条件的问题，充分小的乘子步长仍可保证收敛。

## 公开程序的目的

在例 2.4 中，第 63 步的乘子已经非常接近初值。只看数值轨道，很容易将它误判为周期轨道。精确运算表明，每轮更新后的原始残差范数平方恒为 `1/1002500`。另一个独立的整数递推论证表明，任意两步的乘子都不相同。

我们公开问题数据、计算程序和 Lean 证明，方便读者从原始 ADMM 更新式复核上述结论，改变步长构造自己的算例，并查阅 AI 提出候选反例后研究者采用的检验方法。运行验证程序无需调用 AI 模型，也无需提供 API 密钥。

## 复现三个反例

在仓库根目录或补充材料解压目录中运行以下命令。复现环境采用 Python 3.13.5，依赖版本见 [requirements.txt](requirements.txt)。

```bash
python3.13 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python verify.py
```

Windows 用户可在 PowerShell 中用 `py -3.13 -m venv .venv` 创建环境，再运行 `.venv\Scripts\Activate.ps1`。三个算例全部通过后，终端显示 `All three examples passed.`。程序在 `outputs/` 下临时保存计算结果，仓库中的证书文件保持不变。

| 期刊稿位置 | 数学结论 | 程序与证明 |
|---|---|---|
| 定理 2.1、例 2.4 | 每个给定的正相对步长都有单一投影分支上的旋转反例。标准步长算例中的乘子永不重复。 | [构造程序](supplement/verify_rotation.py) · [一般定理](supplement/lean/Theorem21.lean) · [标准步长](supplement/lean/StandardStep.lean) |
| 定理 4.2、推论 4.3 | 最小周期为 66，132 个投影符号条件严格成立。数据受到充分小的扰动后，允许初值随之变化，周期轨道仍然存在。 | [两套算法复算](python/verify_certificate_pair.py) · [完整轨道](certificates/orbit_66.json) · [形式化范围](supplement/README.md) |
| 命题 4.5、推论 4.6 | 最小周期为 23，69 个投影符号条件严格成立。从分块坐标中满足 $e^\top P e<1/4000$ 的开椭球出发，迭代逐相位收敛到该轨道。 | [有理数输入](certificates/period23_instance.json) · [验证程序](python/verify_period23_certificate.py) · [计算结果](certificates/period23_certificate.json) |
| 定理 4.4 | 对周期 66 的问题，区分 KKT 点附近的局部稳定区间与指定初值的收敛区间。 | [步长分析](python/certify_relaxed_multiplier_interval_theory.py) · [区间结果](certificates/relaxed_multiplier_summary.md) |

## 进一步核验

```bash
python supplement/verify_rotation.py --show-data
python supplement/verify_rotation.py --step 1/100
python verify.py --full
python -m pytest -q
```

第一条命令输出两个 Hessian 矩阵和可行初值。第二条命令根据指定步长重新构造问题。第三条命令还会逐字节比较重新生成的七个文件，核对已有的 MATLAB 结果，检查预印本中的步长结论和研究记录。全部通过时显示 `Full Python verification passed.`。最后一条命令运行维护中的两套测试。

[Lean 4 证明](supplement/README.md#machine-checked-proof)覆盖定理 2.1 中任意正相对步长的存在性结论，Python 程序可以对指定的正有理步长构造并验证具体算例。[MATLAB 程序](matlab/README.md)用于独立复算周期 66 的例子。

## 论文版本与研究过程

仓库中的 [PDF](paper/slack_admm_arxiv.pdf) 对应 [arXiv 预印本](https://arxiv.org/abs/2608.14396v1)。预印本定理 3.2 的反例范围为 $0<\vartheta\le80/119$。期刊稿第 2 节的旋转构造覆盖所有 $\vartheta>0$。两版结果的编号见[对照表](docs/REPRODUCIBILITY.md#paper-versions)。原有的 [两个周期反例验证入口](python/verify_all.py) 仍可使用。

Codex 先指定投影分支序列，再搜索问题参数。Kimi Code 先运行 ADMM，再从迭代中识别重复分支。后来在 Lean 形式化过程中，我们改为先指定乘子的旋转，再反求 Hessian 矩阵。两次搜索的起始材料、人工指导和用量统计方式各有差异，记录可用于比较研究方法，无法据此给模型排名。

| 位置 | 内容 |
|---|---|
| [supplement/](supplement/README.md) | 旋转反例、Lean 定理、形式化范围和上游工作 |
| [python/](python/README.md) · [matlab/](matlab/README.md) · [certificates/](certificates/) | 验证程序、问题数据、精确计算结果 |
| [research-process/](research-process/INDEX.md) | 两条搜索路线、数值试验与未成功的尝试 |
| [provenance/](provenance/README.md) · [脱敏交互记录](INTERACTION_TRANSCRIPT.md) | 人工指导、用量统计和首次精确验证的记录 |
| [tests/](tests/) · [python/tests/](python/tests/) · [自动检查](.github/workflows/certificate.yml) | 回归测试及持续集成配置 |

## 引用与许可

引用前期结果请注明[预印本](https://arxiv.org/abs/2608.14396)。使用本版程序时，请同时保留[程序引用信息](CITATION.cff)及对应的 Git 提交编号或压缩包校验值。[更新记录](CHANGELOG.md)区分开发中的改动和历史版本。

本项目的程序与机器可读证书数据采用 [MIT 许可](LICENSE)，各文件另有声明的部分按相应声明执行。两个周期反例的 Lean 证明基于 David I. Goldstick 的 [v1.1.0 形式化工作](https://doi.org/10.5281/zenodo.24658161)，保留了 [Apache 2.0 许可](supplement/lean/LICENSE)、[来源说明](supplement/lean/NOTICE.md)和[上游引用信息](supplement/lean/CITATION.cff)。论文及研究记录中的文字材料不在 MIT 授权范围内。
