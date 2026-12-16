local M = {
    fields = { "part", "chapter", "page", "paragraph", "line" },
    keys = {
        [""] = "page",
        P = "part",
        ch = "chapter",
        l = "line",
        p = "page",
        s = "paragraph",
    },
    delims = {
        between_fields = "\\addcomma\\addspace",
        after_prenote = nil,
        --after_prenote = "\\addcomma",
    }
}

local def = require("rootmos-utils").def

function M.parse(str)
    local function whitespace(i)
        local _, j = str:find("^%s*", i)
        return j + 1
    end

    local function field(f, i)
        local j = i+#f
        if str:sub(i, j-1) ~= f then
            return nil, i
        end
        i = j

        _, j = str:find("^{[^}]+}", i)
        if j ~= nil then
            return str:sub(i+1,j-1), j + 1
        end

        _, j = str:find("^%d+", i)
        if j == nil then
            return nil, i
        end

        local x = tonumber(str:sub(i, j))
        i = j + 1

        _, j = str:find("^%-%d+", i)
        if j == nil then
            return x, i
        end

        local y = tonumber(str:sub(i+1, j))
        return {x, y}, j + 1
    end

    local fs = {}

    local i, v = whitespace(1), nil
    while true do
        local i0 = i
        for f, k in pairs(M.keys) do
            v, i = field(f, i)
            if v ~= nil then
                fs[k] = v
                i = whitespace(i)
            end
        end
        if i0 == i then
            break
        end
    end


    if str:sub(i, i) == "," then
        i = whitespace(i+1)
    end

    local tail = str:sub(i)
    if tail ~= "" then
        fs.tail = tail
    end

    return fs
end

local function render_value(v)
    local t = type(v)
    if t == "number" or t == "string" then
        return v, false
    elseif t == "table" then
        return v[1] .. "-" .. v[2], true
    else
        error(string.format("unable to render value: %s", v))
    end
end

function M.citloc(s)
    local fs, r = M.parse(s), ""
    for _, k in ipairs(M.fields) do
        local v = fs[k]
        if v ~= nil then
            if k ~= "tail" then
                local s, plural = render_value(v)
                if r ~= "" then
                    r = r .. M.delims.between_fields
                end
                r = r .. string.format("\\bibstring{%s%s}~", k, plural and "s" or "")
                r = r .. s
            end
        end
    end

    if fs.tail then
        if r ~= "" then
            r = r .. M.delims.between_fields .. " "
        end
        r = r .. fs.tail
    end

    return r .. "{}"
end

function M.setup_notes_commands()
    local lparse = require("lparse")

    def("prenote", function()
        local n = lparse.scan("m")
        n = M.citloc(n)
        if n ~= "" then
            local a = M.delims.after_prenote
            if a ~= nil and a ~= "" then
                tex.print(n, a)
            else
                tex.print(n)
            end
        end
    end)

    def("postnote", function()
        local n = lparse.scan("m")
        n = M.citloc(n)
        tex.print(n)
    end)
end

function M.setup()
    M.setup_notes_commands()
end

return M
