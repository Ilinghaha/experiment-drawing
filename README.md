# 实验画图 · experiment-drawing

An agent skill that turns Chinese course-assignment requirements into clean, black-and-white UML diagrams as **hand-written SVG**, exported to **white-background PNG** ready to paste into Word. Covers use case, class, sequence, activity, state, ER, and deployment diagrams.

给软件工程、数据库等课程实验题画 UML 图的 Agent Skill。输入题目需求文字，输出**规整、白底、可直接粘进 Word** 的图：用例图、类图、顺序图、活动图、状态图、ER 图、部署图。

![出图示例：图书馆借阅系统用例图](docs/preview.png)

上图由本技能生成（`docs/preview.svg`，渲染脚本产出 `docs/preview.png`）：参与者、系统边界、用例椭圆、«include» 虚线 + 开放箭头，全部正交或直线绘制。

## 特点

- **手写 SVG 绝对坐标**，横平竖直，不用 PlantUML / Mermaid / Graphviz / draw.io
- **标准 UML 形状**：判定节点是真菱形，泛化是空心三角，«include» 是虚线 + 开放箭头
- **白底 PNG**，画布接近 A4 竖版比例，缩到 16cm 宽仍看得清
- **交付前强制自检**：10 项清单逐条过一遍，不通过就重画
- 交付时附约 100 字的**解题思路**（需求怎么变成图元素），不是设计说明

为什么不用现成工具（都是实测结论）：PlantUML 活动图的判定节点是扁六边形且无法配置；Mermaid 的泳道布局会崩；Graphviz 强制单列、比例失控；draw.io 无头截图只输出空白。

## 目录结构

```
SKILL.md                     技能主文件：铁律、工作流、自检清单、交付格式
references/uml-elements.md   七种图的元素画法、坐标公式、需求→元素映射表
scripts/render_svg.ps1       SVG → 白底 PNG（Edge 无头截图 + 白底校验）
assets/template.svg          起手模板（白底、菱形、箭头、虚线现成写法）
docs/preview.svg             示例图源文件（README 预览用）
```

## 安装

把整个仓库放进你的 skills 目录，**文件夹名必须与 `SKILL.md` 里的 `name` 一致**（`experiment-drawing`）：

```bash
# 方式一：直接克隆（目录名天然正确）
git clone https://github.com/Ilinghaha/experiment-drawing.git <你的 skills 目录>/experiment-drawing

# 方式二：已经克隆过，做软链接
ln -s /path/to/experiment-drawing <你的 skills 目录>/experiment-drawing
```

Windows 下软链接需要管理员权限，直接复制文件夹也可以，只要保证目录名是 `experiment-drawing`。

## 使用

装好后直接提需求，例如：

> 某图书借阅管理系统……试画出该系统的类图。

或对已有图提修改：

> 这张图少了根线 / 多了个框 / 字太小 / 要白底。

单独跑渲染脚本：

```powershell
powershell -NoProfile -File scripts/render_svg.ps1 -SvgPath "C:\work\用例图.svg" -Scale 3
```

输出会打印实际像素、左上角像素值，并校验 `WHITE-BG: OK`。

## 环境要求

- Windows + PowerShell 5.1 及以上（脚本已做兼容处理，含中文编码与 stderr 判定两个坑）
- Microsoft Edge（或任意 Chromium 内核浏览器，用 `-EdgePath` 指定）
- macOS / Linux 把 Edge 换成 Chrome/Chromium 的同名命令行参数即可，SVG 本身与平台无关

## 自检清单（摘要）

白底不透明 · 字不出框 · 类框两条分隔线齐全 · 线不穿框 · 箭头方向正确 · 菱形/三角形状标准 · 文字（多重性、序号、标签）齐全 · 与需求逐条对齐 · 留白均衡 · 16cm 宽下字号可读

## License

MIT，见 [LICENSE](LICENSE)。