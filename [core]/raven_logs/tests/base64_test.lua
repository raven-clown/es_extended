local B = load_module("[core]/raven_logs/server/lib/base64.lua")

test("decode_known_vectors", function()
    eq(B.decode("TWFu"), "Man")
    eq(B.decode("TWE="), "Ma")
    eq(B.decode("TQ=="), "M")
    eq(B.decode(""), "")
end)

test("decode_binary_with_zero_bytes", function()
    eq(B.decode("AAEC/w=="), "\0\1\2\255")
end)

test("decode_range_of_a_data_uri", function()
    local uri = "data:image/webp;base64,TWFuTWFu"
    local start, mime = B.payload(uri)
    eq(mime, "image/webp")
    eq(B.decode(uri, start, #uri), "ManMan")
    eq(B.decode(uri, start, start + 3) .. B.decode(uri, start + 4, #uri), "ManMan")
end)

test("decode_long_input_across_flush_boundary", function()
    local raw = {}
    for i = 1, 4000 do
        raw[i] = string.char(i % 256)
    end
    raw = table.concat(raw)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out = {}
    for i = 1, #raw, 3 do
        local a, b, c = raw:byte(i, i + 2)
        local n = a << 16 | (b or 0) << 8 | (c or 0)
        local s = {}
        for k = 3, 0, -1 do
            local v = n >> (6 * k) & 63
            s[#s + 1] = alphabet:sub(v + 1, v + 1)
        end
        if not b then s[3], s[4] = "=", "=" elseif not c then s[4] = "=" end
        out[#out + 1] = table.concat(s)
    end
    eq(B.decode(table.concat(out)), raw)
end)
