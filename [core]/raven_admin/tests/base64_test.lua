local B64 = load_module("[core]/raven_admin/client/base64.lua")

test("encodes_like_the_standard_alphabet_with_padding", function()
    eq(B64.encode(""), "")
    eq(B64.encode("f"), "Zg==")
    eq(B64.encode("fo"), "Zm8=")
    eq(B64.encode("foo"), "Zm9v")
    eq(B64.encode("foobar"), "Zm9vYmFy")
    eq(B64.encode("\0\255\254"), "AP/+")
end)

test("long_binary_input_keeps_its_length", function()
    local parts = {}
    for i = 1, 30000 do
        parts[i] = string.char(i % 256)
    end
    local s = table.concat(parts)
    local out = B64.encode(s)
    eq(#out, 40000)
    eq(out:sub(1, 8), "AQIDBAUG")
end)
