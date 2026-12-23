-- Prints how many beasts players' data covers: first a changelog line, then
-- (not for the changelog) how many Handbook beasts nobody has confirmed yet.
-- Run from the repo root: lua tools/coverage.lua
local ns = {}
-- L10n.lua first: Data.lua words the coverage line through ns.T (English here).
for _, file in ipairs({ "L10n.lua", "Data.lua", "Community.lua", "Handbook.lua" }) do
    assert(loadfile(file))(nil, ns)
end
local c = ns.Coverage()
print("- " .. ns.CoverageText(c) .. ".")
print(("(not for the changelog) %d Handbook beasts not confirmed yet."):format(c.handbookOnly))
