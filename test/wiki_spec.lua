local t = require "ttymap.test"

local root = package.searchpath("plugin.wiki", package.path):gsub("lua/plugin/wiki/init%.lua$", "")

local function fixture(name)
    local f = assert(io.open(root .. "test/fixtures/" .. name))
    local body = f:read("a")
    f:close()
    return body
end

local function open_kyoto()
    require "plugin.wiki"
    t.http("list=geosearch", fixture("geosearch.json"))
    t.http("prop=extracts", fixture("extracts.json"))
    t.keys("i")
    t.step(5)
end

describe("wiki", function()
    it("lists nearby articles with their distance on i", function()
        open_kyoto()
        local s = t.screen()
        assert(s:find("Sanjo Ohashi  121m", 1, true), s)
        assert(s:find("Pontocho  1.5km", 1, true), s)
        assert(s:find("wiki: 2 articles nearby", 1, true), s)
    end)

    it("shows the summary on Enter and the list again on Esc", function()
        open_kyoto()
        t.keys("C-n", "Enter")
        local s = t.screen()
        assert(s:find("Pontocho is a dining area", 1, true), s)
        assert(not s:find("Sanjo Ohashi", 1, true), s)
        t.keys("Esc")
        assert(t.screen():find("Sanjo Ohashi  121m", 1, true), t.screen())
    end)

    it("leaves the map's keys to the map while an article is open", function()
        open_kyoto()
        t.keys("Enter")
        t.step(300)
        local before = ttymap.map.camera()
        t.keys("a", "l")
        t.step(60)
        local after = ttymap.map.camera()
        assert(after.zoom > before.zoom, "a zooms in")
        assert(after.lon > before.lon, "l pans right")
        assert(not t.screen():find("Pontocho", 1, true), t.screen())
    end)

    it("opens from the palette and closes on q", function()
        require "plugin.wiki"
        t.http("list=geosearch", fixture("geosearch.json"))
        t.http("prop=extracts", fixture("extracts.json"))
        t.keys(":", "Toggle wiki", "Enter")
        t.step(5)
        assert(t.screen():find("Sanjo Ohashi", 1, true), t.screen())
        t.keys("q")
        assert(not t.screen():find("Sanjo Ohashi", 1, true), t.screen())
    end)

    it("asks again for where the map is now on r", function()
        require "plugin.wiki"
        ttymap.map.set_camera({ lon = 135.7722, lat = 35.0092 })
        t.step()
        t.http(
            "gscoord=35.681200|139.767100",
            [[{"query":{"geosearch":[
            {"title":"Tokyo Station","lat":35.6812,"lon":139.7671,"dist":40}]}}]]
        )
        t.http("list=geosearch", fixture("geosearch.json"))
        t.http("prop=extracts", fixture("extracts.json"))
        t.keys("i")
        t.step(5)
        assert(not t.screen():find("Tokyo Station", 1, true), t.screen())
        ttymap.map.set_camera({ lon = 139.7671, lat = 35.6812 })
        t.step()
        t.keys("r")
        t.step(5)
        local s = t.screen()
        assert(s:find("Tokyo Station  40m", 1, true), s)
        assert(not s:find("Sanjo Ohashi", 1, true), s)
    end)

    it("warns when Wikipedia does not answer", function()
        require "plugin.wiki"
        t.http("list=geosearch", 503)
        t.keys("i")
        t.step(5)
        assert(t.screen():find("wiki: fetch failed", 1, true), t.screen())
    end)

    it("says so when nothing is nearby", function()
        require "plugin.wiki"
        t.http("list=geosearch", [[{"query":{"geosearch":[]}}]])
        t.keys("i")
        t.step(5)
        assert(t.screen():find("wiki: no articles nearby", 1, true), t.screen())
    end)

    it("says in the window what happened instead of Loading...", function()
        require "plugin.wiki"
        t.http("gscoord=0.000000|-150.000000", [[{"query":{"geosearch":[]}}]])
        t.http("gscoord=10.000000|-150.000000", 503)
        t.http("list=geosearch", fixture("geosearch.json"))
        t.http("prop=extracts", fixture("extracts.json"))

        ttymap.map.set_camera({ lon = -150, lat = 0 })
        t.step()
        t.keys("i")
        t.step(5)
        local s = t.screen()
        assert(s:find("No articles near here", 1, true), s)
        assert(not s:find("Loading...", 1, true), s)

        ttymap.map.set_camera({ lon = -150, lat = 10 })
        t.step()
        t.keys("r")
        t.step(5)
        s = t.screen()
        assert(s:find("Wikipedia did not answer", 1, true), s)
        assert(s:find("r  try again", 1, true), s)
        assert(not s:find("Loading...", 1, true), s)

        ttymap.map.set_camera({ lon = 135.7722, lat = 35.0092 })
        t.step()
        t.keys("r")
        t.step(5)
        s = t.screen()
        assert(s:find("Sanjo Ohashi  121m", 1, true), s)
        assert(not s:find("Wikipedia did not answer", 1, true), s)
    end)
end)
