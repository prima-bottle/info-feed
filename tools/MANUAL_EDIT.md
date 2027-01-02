# 手动编辑流程（API 额度用完时，由对话或定时任务里的 Claude 完成）

0. 先运行 `python tools/pending.py`：
   - NONE：没事可做，直接结束（不要抓取）。例外：12 点那一次，如果最近一小时内 data/raw/ 里没有今天的新抓取，就触发抓取（第 1 步）并编 update（午间版）。
   - FULL：今天还没出早间版，但读者电脑上的本地助手已经抓好并写了要点 → 跳过第 1 步，直接编 full。
   - FULL_FETCH：今天还没出早间版，也没有近期抓取 → 先触发抓取（第 1 步），再编 full。
   - UPDATE：有新的抓取（读者点了 ⤓ 或本地助手触发的）→ 跳过第 1 步，直接编 update。
   本地助手（local/worker.py）会给条目打分、把部分摘要换成原网页全文的要点（以【全文要点】开头），prepare_edit.py 会自动合并进来。
1. 抓取：GitHub Actions 的 daily.yml 用 fetch 模式只抓原始条目，存到 `data/raw/日期-时间.json`。
   需要新抓时：
   `echo '{"ref":"main","inputs":{"mode":"fetch","force":"true"}}' | gh api -X POST repos/prima-bottle/info-feed/actions/workflows/daily.yml/dispatches --input -`
   然后 `git pull`，等 `data/raw/` 里出现今天的新文件（通常 2–4 分钟）。
2. 整理材料：`python tools/prepare_edit.py full > brief.txt`（当天已有早间版就用 `update`）。
   它会合并今天所有抓取、去掉编过的，写出 `data/raw/日期-merged.json`，最后一行是 RAW_FILE。
3. 写 digest：按 brief.txt 里的规则和 JSON 格式写一份 digest.json。
   - item_ids / item_id 只能用 brief 里出现过的 id；写完用脚本核对。
   - 只根据条目标题和摘要写，不要编造细节；拿不准的写"据报道"或不写。
   - 艺术 10 件，每件都要填 `work_en`（作品本身的英文/原文标题，不带作者）、`en`（英文作品名 + 作者）；`wiki` 只填作品本身的维基条目，没有就留空，绝不填作者条目（会配上作者头像）。不要和已讲过的重复。
   - 艺术配图（必须做）：每件作品用 WebSearch 找藏馆/档案馆/出版方的作品页，再用 WebFetch 取页面里的原图地址（问它"给出作品图片的完整 URL"），填进 `images`（1–3 个直接图片地址）、`source`（作品页地址）、`source_name`（出处名）。优先官方藏馆图；找不到就留空数组，页面会退回维基查图。不要编造地址，也不要用作者照片、书商页图或无关图片。
   - 简讯 20–40 条；精选 4–6 篇；主线只写有新进展的。
   - 「AI 工作台」6–10 条（技巧、案例、本地部署、创客制造、思考五类都照顾到；创客制造每期至少 2–3 条：开源社区和家庭工坊里用 AI 做 3D 打印、机械臂、无人机、单片机、分布式制造、DIY 创作，也包括工业 AI 应用，优先能落到读者的打印机、语音无人机、机械臂、AI 动画流水线上的；可以用几周前的好文章，不要和 data/aiwork.json 里讲过的重复）；早间版另写 AI 入门课的下一课（lesson），材料里会写明是第几课。
4. 发布：`python tools/manual_publish.py <RAW_FILE> digest.json full|update`
5. 提交推送：`git add docs data && git commit -m "日期 手动编辑版" && git pull --rebase && git push`
