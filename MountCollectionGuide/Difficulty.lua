local _, guide = ...

local function grade(score)
    if score <= 20 then return "简单", "success" end
    if score <= 40 then return "较易", "success" end
    if score <= 60 then return "中等", "neutral" end
    if score <= 80 then return "困难", "warning" end
    return "极难", "destructive"
end

-- Standard reputation points relative to neutral. The last tier alone takes
-- as many points as the first three tiers combined.
local standingPoints = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000 }

local function effort(row, weights)
    if row.reference or row.state == "unknown" or row.state == "unavailable" then return end
    if row.state == "met" then return 0 end
    if row.kind == "vendor" and row.unpriced then return 41, "售价待核实" end
    if row.kind == "drop" and row.chance and row.chance > 0 and row.chance <= 1 then
        local odds = math.log(1 / row.chance) / math.log(10)
        return math.min(100, 22 + 28 * odds), ("记录掉率 %.2f%%"):format(row.chance * 100)
    end
    if row.current and row.required and row.required > 0 then
        local missing = math.max(0, row.required - row.current)
        local gap = math.min(1, missing / row.required)
        if row.kind == "material" then
            local reason = ("%s还差 %d"):format(row.resource, missing)
            if row.chance and row.chance > 0 and row.chance <= 1 then
                -- A relative workload index. Stack sizes and spawn speeds vary by encounter.
                local work = math.max(1, missing / row.chance)
                return math.min(95, 12 + 22 * math.log(work) / math.log(10)), reason
            end
            return row.weight * (.25 + .75 * math.sqrt(gap)), reason
        elseif row.kind == "garrison" then
            return 32 + 30 * gap, "自建路线需将德拉诺要塞升至 3 级"
        elseif row.kind == "cost" then
            local full = weights[row.costType .. "Weight"] or guide.PriceWeight(row.costType, row.required, row.currencyID)
            return 8 + (full - 8) * gap, ("%s还差 %d"):format(row.resource, missing)
        elseif row.kind == "rank" then
            -- Ranked fights get harder towards the end. Even a short final stretch
            -- requires beating the remaining opponents before the vendor unlocks.
            local range = weights.rank
            local fraction = (missing - (row.progress or 0)) / math.max(1, row.required - 1)
            local score = range[1] + (range[2] - range[1]) * math.sqrt(fraction)
            return score, ("%s %d/%d"):format(row.resource, row.current, row.required), "等级挑战"
        elseif row.kind == "renown" then
            local fraction = math.min(1, (missing - (row.progress or 0)) / math.max(1, row.required - 1))
            return 22 + ((weights.renownWeight or 70) - 22) * fraction, "提升名望"
        elseif row.kind == "reputation" then
            local start = standingPoints[row.current]
            local earned = start + (standingPoints[row.current + 1] - start) * (row.progress or 0)
            local remaining = standingPoints[row.required] - earned
            return math.min(90, 22 + 48 * remaining / 42000), "提升声望"
        end
    end
    local estimate = weights[row.kind]
    if row.kind == "achievement" and (row.progress or row.weekReason) then
        local progress = row.progress or 0
        return estimate[1] * (1 - .75 * progress), row.weekReason or ("成就子条件进度约 %.0f%%"):format(progress * 100)
    end
    if estimate then
        local basis = rawget(weights, row.kind) and "专属条件" or "来源估值"
        return estimate[1], estimate[2], basis
    end
end

function guide.RateRequirements(report, mount)
    local hardest, reason, pending = 0, nil, 0
    local complete, unknown, remainder = 0, 0, 1
    for _, row in ipairs(report.rows) do
        local score, why, basis = effort(row, mount.weights)
        row.score = score and math.floor(score + .5)
        if row.state == "unavailable" then
            row.label, row.tone = mount.temporary and "临时坐骑" or (report.unreleased and "未开放" or "绝版"), "destructive"
        elseif row.reference then
            row.label, row.tone = "仅供参考", "muted"
        elseif score == 0 then
            row.label, row.tone = "已满足", "success"
            complete = complete + 1
        elseif score then
            row.label, row.tone = grade(row.score)
            remainder = remainder * (1 - score / 100)
            row.reason, row.basis = why, basis
            pending = pending + 1
            if score > hardest then hardest, reason = score, why end
        else
            row.label, row.tone = "待核实", "muted"
            unknown = unknown + 1
        end
    end
    report.complete, report.total = complete, complete + pending + unknown
    if report.unavailable then
        report.score, report.label, report.tone = 115, mount.temporary and "临时坐骑" or (report.unreleased and "未开放" or "绝版"), "destructive"
        report.summary = mount.temporary and "仅供临时使用，无法永久获得" or (report.unreleased and "未确认正式开放" or "绝版坐骑")
    elseif report.alternative then
        report.showLocation = true
        report.score, report.label, report.tone = 101, "多来源", "muted"
        report.summary = report.alternative
    elseif report.uncertain then
        report.showLocation = true
        report.score, report.label, report.tone = 101, "未知", "muted"
        report.summary = report.uncertain
    elseif mount.hidden or mount.placeholder then
        report.score, report.label, report.tone = 110, "角色受限", "warning"
        report.summary = "图鉴对当前角色隐藏，获取资格待核实"
    elseif report.multiple then
        report.showLocation = true
        report.score, report.label, report.tone = 101, "多来源", "muted"
        report.summary = "图鉴包含多条线索，需核对适用路线。各项单独估计。"
    elseif pending > 0 then
        -- Blend the hardest step with bounded cumulative effort. Adding an easy
        -- errand should change the result less than adding another major hurdle.
        report.score = math.floor((hardest + 100 * (1 - remainder)) / 2 + .5)
        report.label, report.tone = grade(report.score)
        report.summary = ("综合难度 %d/100 · %s"):format(report.score, reason)
        if pending > 1 then report.summary = report.summary .. (" · %d 项未完成"):format(pending) end
        if unknown > 0 then report.summary = report.summary .. (" · %d 项待核实"):format(unknown) end
    elseif unknown > 0 or complete == 0 then
        report.showLocation = true
        report.score, report.label, report.tone = 101, "未知", "muted"
        report.summary = "缺少可评估的条件"
    else
        report.score, report.label, report.tone = 0, "已满足", "success"
        report.summary = "已满足列出的条件，请核对领取或购买方式"
    end
    if mount.collected and not mount.temporary then
        report.showLocation = nil
        report.score, report.label, report.tone, report.summary = 125, "已获得", "success", "当前角色的条件仅供参考"
    end
    return report
end

function guide.RateCriterion(row)
    if row.state == "met" then
        row.label, row.tone = "已满足", "success"
    elseif row.state == "unknown" then
        row.label, row.tone = "待核实", "muted"
    elseif row.current and row.required and row.required > 1 then
        local gap = math.max(0, 1 - row.current / row.required)
        row.label, row.tone = grade(10 + 50 * gap)
        row.reason = "按剩余比例估计"
    elseif row.achievementID then
        row.label, row.tone = grade(guide.SourceWeights.achievement[1])
        row.reason = "子成就未完成"
    else
        row.label, row.tone = "未完成", "muted"
    end
end
