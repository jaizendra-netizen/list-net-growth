package.path = "./?.lua;./?/init.lua;" .. package.path
local M = require("list_net_growth")
local fails = 0
local function check(name, ok) print((ok and "ok   " or "FAIL ") .. name); if not ok then fails = fails + 1 end end
local function near(a, b) return math.abs(a - b) < 1e-9 end

-- hand check: start 1000; Jan +200 -30 -10 = +160 -> 1160; Feb +100 -50 -50 = 0 -> 1160 (rows given out of order)
local rows = M.from_csv("month,new_subscribers,unsubscribes,bounced\n2026-02,100,50,50\n2026-01,200,30,10\n", 1000)
check("sorted by month", rows[1].month == "2026-01" and rows[2].month == "2026-02")
check("opening of the second month is the closing of the first", rows[1].opening == 1000 and rows[1].closing == 1160 and rows[2].opening == 1160)
check("lost = unsubscribes + bounced", rows[1].lost == 40 and rows[2].lost == 100)
check("net change", rows[1].net == 160 and rows[2].net == 0 and rows[2].closing == 1160)
check("growth rate = net / opening", near(rows[1].growth, 0.16) and rows[2].growth == 0)
check("churn rate = lost / opening", near(rows[1].churn, 0.04) and near(rows[2].churn, 100 / 1160))
local t = M.total(rows)
check("totals", t.new == 300 and t.lost == 140 and t.net == 160 and t.opening == 1000 and t.closing == 1160)
check("total rates against the opening size", near(t.growth, 0.16) and near(t.churn, 0.14))

-- the README sample, worked by hand: start 5000
local f = assert(io.open("sample.csv")); local s = M.from_csv(f:read("a"), 5000); f:close()
local closing = { 5320, 5600, 5980, 6200, 6300, 6300 }
local ok = #s == 6
for i, c in ipairs(closing) do ok = ok and s[i] and s[i].closing == c end
check("sample closing sizes", ok)
check("sample march", s[3].month == "2026-03" and s[3].opening == 5600 and s[3].lost == 120 and s[3].net == 380 and near(s[3].growth, 380 / 5600))
check("sample june", s[6].lost == 200 and s[6].net == 0 and near(s[6].churn, 200 / 6300) and near(s[6].growth, 0))
local st = M.total(s)
check("sample totals", st.new == 2000 and st.lost == 700 and st.net == 1300 and st.closing == 6300 and near(st.growth, 0.26) and near(st.churn, 0.14))

local z = M.from_csv("month,new_subscribers,unsubscribes,bounced\n2026-01,100,10,5\n")
check("default start is 0, growth and churn are n/a", z[1].opening == 0 and z[1].closing == 85 and z[1].growth == nil and z[1].churn == nil)
check("n/a is printed", M.render(z):match("n/a"))
local m = M.from_csv("month,new_subscribers,unsubscribes,bounced\n2026-01,10,0,0\n2026-01,5,1,1\n")
check("rows for the same month are added", #m == 1 and m[1].new == 15 and m[1].lost == 2)
local bad, err = pcall(M.from_csv, "month,new_subscribers,unsubscribes,bounced\n2026-01,10,20,5\n", 5)
check("negative closing size is an error", not bad and err:match("negative"))
check("exactly zero closing is allowed", pcall(M.from_csv, "month,new_subscribers,unsubscribes,bounced\n2026-01,10,10,5\n", 5))
check("missing column", not pcall(M.from_csv, "month,new_subscribers\n2026-01,5\n"))
check("non-numeric count", not pcall(M.from_csv, "month,new_subscribers,unsubscribes,bounced\n2026-01,a,0,0\n"))
check("bad start", not pcall(M.from_csv, "month,new_subscribers,unsubscribes,bounced\n2026-01,1,0,0\n", -1))
check("empty input", not pcall(M.from_csv, ""))
os.exit(fails == 0 and 0 or 1)
