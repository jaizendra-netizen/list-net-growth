-- Month by month email list size: new subscribers, losses, net change, growth and churn.
local M = {}

local function split(line)
  local out = {}
  for field in (line .. ","):gmatch("([^,]*),") do out[#out + 1] = field:match("^%s*(.-)%s*$") end
  return out
end

local function count(text)
  if text and text:match("^%d+$") then return tonumber(text) end
  return nil
end

-- rate of part over opening; nil (shown as n/a) when the opening size is 0
local function over(part, opening)
  if opening == 0 then return nil end
  return part / opening
end

-- text: CSV with columns month, new_subscribers, unsubscribes, bounced. Rows for one month are added together.
-- start: list size at the start of the first month (default 0).
function M.from_csv(text, start)
  start = start or 0
  if math.type(start) ~= "integer" or start < 0 then error("start must be a whole number, zero or more", 0) end
  local head, idx, order, by = nil, {}, {}, {}
  for raw in text:gmatch("[^\r\n]+") do
    if raw:match("%S") then
      local cells = split(raw)
      if not head then
        head = cells
        for i, h in ipairs(head) do idx[h] = i end
        for _, need in ipairs({ "month", "new_subscribers", "unsubscribes", "bounced" }) do
          if not idx[need] then error("missing column: " .. need, 0) end
        end
      else
        local name = cells[idx.month]
        if not name or name == "" then error("row without a month", 0) end
        local n, u, b = count(cells[idx.new_subscribers]), count(cells[idx.unsubscribes]), count(cells[idx.bounced])
        if not (n and u and b) then error("counts must be whole numbers, zero or more (" .. name .. ")", 0) end
        if not by[name] then
          by[name] = { month = name, new = 0, unsubscribes = 0, bounced = 0 }
          order[#order + 1] = name
        end
        local r = by[name]
        r.new, r.unsubscribes, r.bounced = r.new + n, r.unsubscribes + u, r.bounced + b
      end
    end
  end
  if not head then error("empty input", 0) end
  table.sort(order)
  local rows, size = {}, start
  for _, name in ipairs(order) do
    local r = by[name]
    r.opening = size
    r.lost = r.unsubscribes + r.bounced
    r.net = r.new - r.lost
    r.closing = r.opening + r.net
    if r.closing < 0 then error("list size would go negative in " .. name .. " (opening " .. r.opening .. ", lost " .. r.lost .. ", new " .. r.new .. ")", 0) end
    r.growth, r.churn = over(r.net, r.opening), over(r.lost, r.opening)
    size = r.closing
    rows[#rows + 1] = r
  end
  return rows
end

-- totals over the whole period, rates against the opening size of the first month
function M.total(rows)
  local t = { month = "TOTAL", new = 0, unsubscribes = 0, bounced = 0, lost = 0, net = 0, opening = 0, closing = 0 }
  if #rows > 0 then t.opening, t.closing = rows[1].opening, rows[#rows].closing end
  for _, r in ipairs(rows) do
    t.new, t.unsubscribes, t.bounced = t.new + r.new, t.unsubscribes + r.unsubscribes, t.bounced + r.bounced
    t.lost, t.net = t.lost + r.lost, t.net + r.net
  end
  t.growth, t.churn = over(t.net, t.opening), over(t.lost, t.opening)
  return t
end

local function pct(v)
  if v == nil then return "n/a" end
  return string.format("%.1f%%", v * 100)
end

function M.render(rows)
  local out = { string.format("%-9s %9s %7s %7s %8s %9s %8s %8s", "month", "opening", "new", "lost", "net", "closing", "growth", "churn") }
  local function line(r)
    out[#out + 1] = string.format("%-9s %9d %7d %7d %8d %9d %8s %8s", r.month, r.opening, r.new, r.lost, r.net, r.closing, pct(r.growth), pct(r.churn))
  end
  for _, r in ipairs(rows) do line(r) end
  line(M.total(rows))
  return table.concat(out, "\n") .. "\n"
end

return M
