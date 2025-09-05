-- diff.lua -- lightweight table diff for lua --
-- by efrec -- GNU GPL -- v2 or later -- 2025 --

---Produce a simple diff set between two tables.
---@param old table
---@param new table
---@return table?
local function difftbl(old, new)
	local type = type -- speedup

	local d = {}

	-- hash maps
	local length = 0
	for k, v_o in pairs(old) do
		if type(k) ~= "number" then
			local v_n = new[k]
			if v_n == nil then
				d[k] = "nil"
			elseif type(v_o) == "table" and type(v_n) == "table" then
				local sub = difftbl(v_o, v_n)
				if sub ~= nil then d[k] = sub end
			elseif v_o ~= v_n then
				d[k] = v_n
			end
		elseif k > length then
			length = k
		end
	end
	for k, v_n in pairs(new) do
		if old[k] == nil then
			if type(k) ~= "number" then
				d[k] = v_n
			elseif k > length then
				length = k
			end
		end
	end

	-- sequential arrays
	local del = 0
	for i = 1, length do
		local v_o = old[i - del]
		local v_n = new[i]
		if v_n == nil and v_o ~= nil then
			d[i] = "nil"
			del = del + 1
		elseif type(v_o) == "table" and type(v_n) == "table" then
			local sub = difftbl(v_o, v_n)
			if sub ~= nil then d[i] = sub end
		elseif v_o ~= v_n then
			d[i] = v_n
			if v_o == nil then
				del = del - 1
			end
		end
	end

	-- no change => nil
	if next(d) ~= nil then
		return d
	end
end

if table and not table.diff then
	table.diff = difftbl
end

return {
	diff = difftbl,
}