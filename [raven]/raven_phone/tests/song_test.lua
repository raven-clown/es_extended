local Song = load_module("raven_phone/shared/domain/song.lua")

test("a_link_gives_the_number_of_its_clip_and_nothing_else", function()
    for _, link in ipairs({ "https://www.youtube.com/watch?v=dQw4w9WgXcQ", " https://youtu.be/dQw4w9WgXcQ?t=4 ", "https://music.youtube.com/watch?v=dQw4w9WgXcQ&list=x", "https://m.youtube.com/watch?app=m&v=dQw4w9WgXcQ", "https://youtube.com/shorts/dQw4w9WgXcQ", "https://www.youtube.com/embed/dQw4w9WgXcQ" }) do
        eq(Song.ofLink(link), "dQw4w9WgXcQ")
    end
    for _, bad in ipairs({ "dQw4w9WgXcQ", "https://evil.com/youtube.com/watch?v=dQw4w9WgXcQ", "https://notyoutube.com/watch?v=dQw4w9WgXcQ", "https://youtu.be/short", "https://youtu.be/dQw4w9WgXcQtoolong", "javascript:youtu.be/dQw4w9WgXcQ", ("https://youtu.be/dQw4w9WgXcQ?"):rep(20) }) do
        eq(Song.ofLink(bad), nil)
    end
    eq({ Song.isId("dQw4w9WgXc'"), Song.isId(5), Song.isId("dQw4w9WgXcQ") }, { false, false, true })
end)

test("titles_lose_the_marks_of_web_pages_and_stay_whole", function()
    eq(Song.plain("Rock &amp; Roll &#39;75 &lt;b&gt; &amp;lt; &nope;"), "Rock & Roll '75 <b> &lt; &nope;")
    eq({ Song.short("เพลงรัก", 3), Song.short("abc", 3), Song.short("\xff", 3) }, { "เพล", "abc", "" })
end)

test("a_length_becomes_seconds", function()
    eq({ Song.seconds("PT3M21S"), Song.seconds("PT1H2M3S"), Song.seconds("P1DT1S"), Song.seconds("PT45S"), Song.seconds("x"), Song.seconds(nil) }, { 201, 3723, 86401, 45, 0, 0 })
end)
